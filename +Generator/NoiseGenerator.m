classdef NoiseGenerator < Generator.IGenerator
    properties (Access = private)
        amplitude
    end
    
    methods
        function obj = NoiseGenerator(fs, sigLen)
            obj@Generator.IGenerator(fs, sigLen, "NOISE");
            obj.amplitude = 1.0;
        end
        
        function configure(obj, amp)
            obj.amplitude = amp;
        end
        
        function sig = generate(obj)
            N = round(obj.fs * obj.sigLen);
            sig = obj.amplitude * (randn(N, 1) + 1i * randn(N, 1)) / sqrt(2);
        end
    end
end