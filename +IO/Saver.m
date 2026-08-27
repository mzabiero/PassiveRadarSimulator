classdef Saver < handle
    properties (Access = private)
        parser
    end
    
    methods
        function obj = Saver()
            obj.parser = IO.Parser();
        end
        
        function saveMat(obj, filename, metadata, iqSignal)
            dataStruct = obj.parser.packData(metadata, iqSignal);
            save(filename, '-struct', 'dataStruct');
        end
        
        function saveBin(obj, filename, metadata, iqSignal)
            Logger.debug("Saving file %s", filename);
            dataStruct = obj.parser.packData(metadata, iqSignal);
            
            fid = fopen(filename, 'w');
            if fid == -1
                error('Saver:FileWriteError', 'Nie mozna otworzyc pliku do zapisu.');
            end
            
            headerJson = jsonencode(dataStruct.header);
            headerLen = uint32(length(headerJson));
            
            fwrite(fid, headerLen, 'uint32');
            fwrite(fid, headerJson, 'char');
            
            sigLen = uint32(length(dataStruct.signalIQ));
            fwrite(fid, sigLen, 'uint32');
            
            fwrite(fid, real(dataStruct.signalIQ), 'double');
            fwrite(fid, imag(dataStruct.signalIQ), 'double');
            
            fclose(fid);
        end
        
        function dataStruct = loadMat(obj, filename)
            dataStruct = obj.parser.parseMat(filename);
        end
        
        function dataStruct = loadBin(obj, filename)
            dataStruct = obj.parser.parseBin(filename);
        end
    end
end