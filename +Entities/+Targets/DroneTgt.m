classdef DroneTgt < Entities.Targets.ITarget
    properties (GetAccess = public, SetAccess = private)
        blades
        bladeLength
        rpm
        bladeRcs
    end
    
    methods
        function obj = DroneTgt(pos, vel, rcs, bladeRcs, blades, bladeLength, rpm)
            obj@Entities.Targets.ITarget(pos, vel, rcs);
            obj.bladeRcs = bladeRcs;
            obj.blades = blades;
            obj.bladeLength = bladeLength;
            obj.rpm = rpm;
        end
        
        function sigOut = modulateSignal(obj, sigIn, t, lambda, phi_bi, v_bi)
            omega = 2 * pi * (obj.rpm / 60);
            numPoints = 100;
            dr = obj.bladeLength / numPoints;
            p_vec = linspace(0, obj.bladeLength, numPoints);
            
            fd = -v_bi / lambda;
            bodyDoppler = exp(1i * 2 * pi * fd * t);
            
            bodyEcho = sqrt(obj.rcs) * sigIn .* bodyDoppler;
            
            bladesEcho = zeros(size(sigIn));
            for n = 1:obj.blades
                Logger.debug("Simulating drone: %d / %d blade", n, obj.blades)
                phi_offset = 2 * pi * (n - 1) / obj.blades;
                phi_t = omega * t + phi_offset;
                
                singleBlade = zeros(size(sigIn));
                for p = p_vec
                    phase = (4 * pi * p / lambda) .* cos(phi_bi) .* cos(phi_t);
                    singleBlade = singleBlade + exp(1i * phase) * dr;
                end
                bladesEcho = bladesEcho + singleBlade .* sigIn;
            end
            
            sigOut = bodyEcho + sqrt(obj.bladeRcs) * bladesEcho .* bodyDoppler;
        end
        
        function sigOut = modulatePoint(obj, sigIn, t, lambda, phi_bi, radius, v_bi)
            omega = 2 * pi * (obj.rpm / 60);
            fd = -v_bi / lambda;
            bodyDoppler = exp(1i * 2 * pi * fd * t);
            
            bodyEcho = sqrt(obj.rcs) * sigIn .* bodyDoppler;
            
            bladesEcho = zeros(size(sigIn));
            for n = 1:obj.blades
                phi_offset = 2 * pi * (n - 1) / obj.blades;
                phi_t = omega * t + phi_offset;
                
                phase = (4 * pi * radius / lambda) .* cos(phi_bi) .* cos(phi_t);
                bladesEcho = bladesEcho + exp(1i * phase);
            end
            
            sigOut = bodyEcho + sqrt(obj.bladeRcs) * bladesEcho .* sigIn .* bodyDoppler;
        end
    end
end