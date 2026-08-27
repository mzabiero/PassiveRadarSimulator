classdef GeneratorBuilder < handle
    methods (Static)
        function gen = build(type, fs, sigLen)
            switch upper(type)
                case 'NOISE'
                    gen = Generator.NoiseGenerator(fs, sigLen);
                case 'DVBT'
                    gen = Generator.DvbtGenerator(fs, sigLen);
                otherwise
                    error('GeneratorBuilder:UnknownType', 'Nieznany typ generatora.');
            end
        end
    end
end