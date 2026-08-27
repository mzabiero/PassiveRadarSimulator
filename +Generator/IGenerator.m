classdef (Abstract) IGenerator < handle
    properties (GetAccess = public, SetAccess = private)
        fs
        sigLen
        type
    end
    
    methods
        function obj = IGenerator(fs, sigLen, type)
            obj.fs = fs;
            obj.sigLen = sigLen;
            obj.type = type;
        end
    end
    
    methods (Abstract)
        configure(obj, varargin)
        generate(obj, duration)
        getParams(obj)
    end
end