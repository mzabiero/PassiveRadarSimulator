classdef DvbtGenerator < Generator.IGenerator
    properties (Access = private)
        bandwidth
        power
    end
    
    methods
        function obj = DvbtGenerator(fs, sigLen)
            obj@Generator.IGenerator(fs, sigLen, "DVBT");
            obj.bandwidth = 7.6e6;
            obj.power = 1.0;
        end
        
        function configure(obj, powerLevel)
            obj.power = powerLevel;
        end
        
        function sig = generate(obj, duration)
            if nargin < 2
                duration = obj.sigLen;
            end
            N = round(obj.fs * duration);
            rawNoise = (randn(N, 1) + 1i * randn(N, 1)) / sqrt(2);
            
            normFreq = (obj.bandwidth / 2) / (obj.fs / 2);
            if normFreq >= 1
                error('Generator:DVBTGenerator:InvalidFS', ...
                    'Czestotliwosc probkowania fs musi byc wyzsza niz 7.6 MHz.');
            end
            
            filterOrder = min(round(N / 10), 200); 
            b = fir1(filterOrder, normFreq);
            
            sig = filter(b, 1, rawNoise);
            
            currentPower = mean(abs(sig).^2);
            sig = sig * sqrt(obj.power / currentPower);
        end
    
        function params = getParams(obj)
            params.power    = obj.power;
            params.fs       = obj.fs;
            params.sigLen   = obj.sigLen;
            params.type  = obj.type;
        end
    end
end