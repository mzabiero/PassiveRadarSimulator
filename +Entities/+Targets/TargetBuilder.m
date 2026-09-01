classdef TargetBuilder < handle
    methods (Static)
        function target= build(tConfig)
            switch upper(tConfig.type)
                case 'PLANE'
                    target = Entities.Targets.PlaneTgt(tConfig.position, tConfig.velocity, tConfig.rcs);
                case 'DRONE'
                    target = Entities.Targets.DroneTgt(tConfig.position, tConfig.velocity, tConfig.rcs, ...
                        tConfig.bladeRcs, tConfig.blades, tConfig.bladeLength, tConfig.rpm);
                case 'CONDRONE'
                    target = Entities.Targets.ConDroneTgt(tConfig.position, tConfig.velocity, tConfig.rcs, ...
                        tConfig.bladeRcs, tConfig.blades, tConfig.bladeLength, tConfig.rpm, tConfig.numPoints);
                case 'BIRD'
                    target = Entities.Targets.BirdTgt(tConfig.position, tConfig.velocity, tConfig.rcs, ...
                        tConfig.wingSpan, tConfig.flapFreq);
                otherwise
                    error('TargetBuilder:UnknownTarget', 'Nieznany typ obiektu.');
            end
        end
    end
end