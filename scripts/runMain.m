%clear; clc; close all;

%%clearTimers();
initProject();
Logger.setLevel(3);
config = jsondecode(fileread('configs/plane_masking.json'));

txParams = config.transmitter;
tx = Entities.Transmitter(txParams.position, ...
                          txParams.fc, ...
                          txParams.power, ...
                          txParams.generatorType, ...
                          txParams.fs, ...
                          txParams.signalLength);

rxPos = config.receiver.position(:);
txPos = tx.position(:);
numTgts = length(config.targets);
targetsList = cell(numTgts, 1);

for i = 1:length(config.targets)
    if iscell(config.targets)
        tConfig = config.targets{i};
    else
        tConfig = config.targets(i);
    end
    targetsList{i} = Entities.Targets.TargetBuilder.build(tConfig);
end

Gui.BistaticViewer.show(txPos, rxPos, targetsList);
%Gui.BistaticViewer.show(txPos, rxPos, targetsList,true);
%%
scene = Engine.Scene(tx, rxPos, targetsList);
[xRef, xSurv] = scene.getSignals();

metadata = tx.getMetadata();
metadata.receiverPosition = rxPos;
metadata.targets = config.targets;
%%
saver = IO.Saver();
ext = config.output.format;
fNameRef = strcat(config.output.filename, "_ref", ext);
fNameSurv = strcat(config.output.filename, "_surv", ext);
if strcmpi(ext, '.bin')
    saver.saveBin(fNameRef, metadata, xRef);
    saver.saveBin(fNameSurv, metadata, xSurv);
elseif strcmpi(ext, '.mat')
    saver.saveMat(fNameRef, metadata, xRef);
    saver.saveMat(fNameSurv, metadata, xSurv);
end