classdef Transmitter < handle
    properties (GetAccess = public, SetAccess = private)
        position
        fc
        signalGenerator
        params
    end

    methods
        function obj = Transmitter(pos, fc, power, genType, fs, sigLen)
            obj.setPosition(pos);
            obj.fc = fc;

            obj.signalGenerator = Generator.GeneratorBuilder.build(genType, fs, sigLen);
            obj.params = obj.signalGenerator.getParams();
            obj.signalGenerator.configure(power);
        end

        function sig = getSignal(obj, duration)
            sig = obj.signalGenerator.generate(duration);
        end

        function setPower(obj, newPower)
            obj.signalGenerator.configure(newPower);
        end

        function setPosition(obj, newPos)
            if numel(newPos) ~= 3
                error('Transmitter:InvalidPosition', 'Wektor pozycji musi zawierac dokladnie 3 elementy [x, y, z].');
            end
            obj.position = newPos(:);
        end

        function setFc(obj, newFc)
            obj.fc = newFc;
        end

        function meta = getMetadata(obj)
            meta.txPosition = obj.position;
            meta.fc = obj.fc;
            genParams = obj.signalGenerator.getParams();
            meta.power = genParams.power;
            meta.fs = genParams.fs; 
            meta.signalLength = genParams.sigLen;
            meta.generatorType = genParams.type;
            meta.timestamp = char(datetime('now', 'Format', 'yyyy-MM-dd_HH-mm-ss'));
        end
    end
end