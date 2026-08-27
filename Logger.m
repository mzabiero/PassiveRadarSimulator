classdef Logger
    methods (Static)
        function setLevel(level)
            % level: 0=NONE, 1=ERROR, 2=INFO, 3=DEBUG
            Logger.internalState(level);
        end
        
        function debug(msg, varargin)
            if Logger.internalState() >= 3
                Logger.printLog('DEBUG', msg, varargin{:});
            end
        end
        
        function info(msg, varargin)
            if Logger.internalState() >= 2
                Logger.printLog('INFO', msg, varargin{:});
            end
        end
        
        function error(msg, varargin)
            if Logger.internalState() >= 1
                Logger.printLog('ERROR', msg, varargin{:});
            end
        end
    end
    
    methods (Static, Access = private)
        function lvl = internalState(newLevel)
            persistent currentLevel;
            if isempty(currentLevel)
                currentLevel = 2; % Domyślnie INFO
            end
            if nargin > 0
                currentLevel = newLevel;
            end
            lvl = currentLevel;
        end
        
        function printLog(levelStr, msg, varargin)
            % Formatowanie odbywa się tylko, jeśli log przeszedł weryfikację
            if ~isempty(varargin)
                msg = sprintf(msg, varargin{:});
            end
            
            timestamp = char(datetime('now', 'Format', 'HH:mm:ss.SSS'));
            fprintf('[%s] [%s] %s\n', timestamp, levelStr, msg);
        end
    end
end