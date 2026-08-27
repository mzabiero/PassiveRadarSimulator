classdef PlaneTgt < Entities.Targets.ITarget
    methods
        function obj = PlaneTgt(pos, vel, rcs)
            obj@Entities.Targets.ITarget(pos, vel, rcs);
        end
        
        function sigOut = modulateSignal(obj, sigIn, t, lambda, ~)
            Logger.debug("Simulation Plane");
            
            fd = -obj.velocity / lambda;
            dopplerPhase = exp(1i * 2 * pi * fd * t);
            sigOut = sqrt(obj.rcs) * sigIn .* dopplerPhase;
        end
    end
end