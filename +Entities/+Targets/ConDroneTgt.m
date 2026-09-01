classdef ConDroneTgt < Entities.Targets.DroneTgt
    properties (GetAccess = public, SetAccess = private)
        numPoints
    end
    
    methods
        function obj = ConDroneTgt(pos, vel, rcs, bladeRcs, blades, bladeLength, rpm, numPoints)
            obj@Entities.Targets.DroneTgt(pos, vel, rcs, bladeRcs, blades, bladeLength, rpm);
            obj.numPoints = numPoints;
        end
        
        function sigOut = modulateSignal(obj, sigIn, t, lambda, phi_bi, v_bi)
            omega = 2 * pi * (obj.rpm / 60);
            dr = obj.bladeLength / obj.numPoints;
            p_vec = linspace(0, obj.bladeLength, obj.numPoints).';
            
            fd = -v_bi / lambda;
            bodyDoppler = exp(1i * 2 * pi * fd * t);
            
            bodyEcho = sqrt(obj.rcs) * sigIn .* bodyDoppler;
            
            bladesEcho = zeros(size(sigIn));
            for n = 1:obj.blades
                Logger.debug("Simulating drone: %d / %d blade", n, obj.blades)
                phi_offset = 2 * pi * (n - 1) / obj.blades;
                phi_t = omega * t.' + phi_offset;
                
                pos_x = p_vec * cos(phi_t);
                
                phase_matrix = (4 * pi / lambda) * cos(phi_bi) * pos_x;
                echo_matrix = exp(1i * phase_matrix) * dr;
                
                singleBlade = sum(echo_matrix, 1).';
                bladesEcho = bladesEcho + singleBlade .* sigIn;
            end
            
            sigOut = bodyEcho + sqrt(obj.bladeRcs) * bladesEcho .* bodyDoppler;
        end
    end
end