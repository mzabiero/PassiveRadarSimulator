classdef (Abstract) ITarget < handle
    properties (GetAccess = public, SetAccess = protected)
        position
        velocity
        rcs
    end
    
    methods
        function obj = ITarget(pos, vel, rcs)
            obj.position = pos;
            obj.velocity = vel;
            obj.rcs = rcs;
        end
    end
    
    methods (Abstract)
        sigOut = modulateSignal(obj, sigIn, t, lambda, phi_bi)
    end
end