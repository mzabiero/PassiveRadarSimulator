classdef Scene < handle
    properties (GetAccess = public, SetAccess = private)
        transmitter Entities.Transmitter
        rxPosition 
        targetList 
        c
    end
    
    methods
        function obj = Scene(tx, rxPos, tgtList)
            obj.transmitter = tx;
            obj.rxPosition = rxPos;
            obj.targetList = tgtList;
            obj.c = 3e8;
        end
        
        function [refSig, survSig] = getSignals(obj)
            fs = obj.transmitter.signalGenerator.fs;
            N = round(obj.transmitter.signalGenerator.sigLen* fs);
            
            txPos = obj.transmitter.position(:);
            rxPos = obj.rxPosition(:);
            
            vecBaseline = rxPos - txPos;
            Rb = norm(vecBaseline);
            delaySamplesRef = round((Rb / obj.c) * fs);
            
            maxDelaySamples = delaySamplesRef;
            numTargets = length(obj.targetList);
            tgtDelays = zeros(numTargets, 1);
            R1_all = zeros(numTargets, 1);
            R2_all = zeros(numTargets, 1);
            phi_bi_all = zeros(numTargets, 1);
            
            for i = 1:numTargets
                Logger.debug("Calculating positions %d / %d target", i, numTargets);
                tgtPos = obj.targetList{i}.position(:);
                vecTx = txPos - tgtPos;
                vecRx = rxPos - tgtPos;
                
                R1 = norm(vecTx);
                R2 = norm(vecRx);
                R1_all(i) = R1;
                R2_all(i) = R2;
                
                cosBistatic = dot(vecTx, vecRx) / (R1 * R2);
                phi_bi_all(i) = 0.5 * acos(cosBistatic);
                
                delaySamplesTgt = round(((R1 + R2) / obj.c) * fs);
                tgtDelays(i) = delaySamplesTgt;
                
                if delaySamplesTgt > maxDelaySamples
                    maxDelaySamples = delaySamplesTgt;
                end
            end
            
            totalSamples = N + maxDelaySamples;
            txDuration = totalSamples / fs;
            txSig = obj.transmitter.getSignal(txDuration);
            
            lambda = obj.c / obj.transmitter.fc;
            t = (0:N-1).' / fs;
            
            idxStartRef = maxDelaySamples - delaySamplesRef + 1;
            refSlice = txSig(idxStartRef : idxStartRef + N - 1);
            
            C0_s = lambda / (4 * pi * Rb);
            refSig = refSlice * C0_s;
            survSig = refSig; 
            
            for i = 1:numTargets
                Logger.debug("Simulating signals: %d / %d target", i, numTargets);
                idxStartTgt = maxDelaySamples - tgtDelays(i) + 1;
                tgtSlice = txSig(idxStartTgt : idxStartTgt + N - 1);
                
                u_tx = vecTx / R1;
                u_rx = vecRx / R2;
                v_bi = -dot(obj.targetList{i}.velocity(:), u_tx + u_rx);
                ampScale = lambda / (sqrt((4 * pi)^3) * R1_all(i) * R2_all(i));
                
                baseEcho = obj.targetList{i}.modulateSignal(tgtSlice, t, lambda, phi_bi_all(i), v_bi);
                survSig = survSig + (ampScale * baseEcho);
            end
        end
    end
end