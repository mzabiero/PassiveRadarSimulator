classdef BirdTgt < Entities.Targets.ITarget
    properties (GetAccess = public, SetAccess = private)
        wingSpan
        flapFrequency
    end
    
    methods
        function obj = BirdTgt(pos, vel, rcs, wingSpan, flapFreq)
            obj@Entities.Targets.ITarget(pos, vel, rcs);
            obj.wingSpan = wingSpan;
            obj.flapFrequency = flapFreq;
        end
        
        function sigOut = modulateSignal(obj, sigIn, t, lambda, phi_bi)
            Logger.debug("Simulation Bird");

            fd = -obj.velocity / lambda;
            bodyDoppler = exp(1i * 2 * pi * fd * t);
            
            omegaFlap = 2 * pi * obj.flapFrequency;
            
            flapPhase = (4 * pi * (obj.wingSpan / 4) / lambda) .* cos(phi_bi) .* sin(omegaFlap * t);
            flapAm = 0.5 * (1 + cos(omegaFlap * t)); 
            
            microDoppler = flapAm .* exp(1i * flapPhase);
            sigOut = sqrt(obj.rcs) * (sigIn .* bodyDoppler .* microDoppler);
        end
    end
end