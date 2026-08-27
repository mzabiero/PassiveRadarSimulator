classdef Parser < handle
    methods
        function obj = Parser()
        end
        
        function dataStruct = packData(obj, metadata, iqSignal)
            dataStruct.header = metadata;
            dataStruct.signalIQ = iqSignal;
        end
        
        function dataStruct = parseMat(obj, filename)
            dataStruct = load(filename);
        end
        
        function dataStruct = parseBin(obj, filename)
            fid = fopen(filename, 'r');
            if fid == -1
                error('Parser:FileReadError', 'Nie mozna otworzyc pliku do odczytu.');
            end
            
            headerLen = fread(fid, 1, 'uint32');
            headerChar = fread(fid, headerLen, '*char')';
            dataStruct.header = jsondecode(headerChar);
            
            sigLen = fread(fid, 1, 'uint32');
            realPart = fread(fid, sigLen, 'double');
            imagPart = fread(fid, sigLen, 'double');
            dataStruct.signalIQ = realPart + 1i * imagPart;
            
            fclose(fid);
        end
    end
end