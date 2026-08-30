clear; clc; close all;

fs = 8e6;
t = (0:fs-1)' / fs;
lambda = 0.5;
sigIn = ones(size(t)); 

figure('Name', 'Analiza Mikrodopplera');

hold on;
lengths = [0.1, 0.25, 0.5, 1.0];
disp("Simulating Lengths");

for l = lengths
    bird = Entities.Targets.BirdTgt([0 0 0], 0, 1, l, 3);
    drone = Entities.Targets.DroneTgt([0 0 0], 0, 0, 1, 3, l, 600);
    %sig = drone.modulateSignal(sigIn, t, lambda, 0, 0);
    sig = bird.modulateSignal(sigIn,t, lambda, 0);
    plot(t, abs(sig));
end
title('Wplyw dlugosci lopaty na modulacje fazy (3 lopaty)');
xlabel('Czas [s]'); ylabel('Faza [rad]');
legend('0.25 m', '0.5 m', '1.0 m');
grid on;

figure;
hold on;
blades_arr = [2, 3, 4];
disp("Simulating number of blades");

for b = blades_arr
    drone = Entities.Targets.DroneTgt([0 0 0], 0, 0, 1, b, 0.5, 600);
    sig = drone.modulateSignal(sigIn, t, lambda, 0, 0);
    plot(t, abs(sig));
end
title('Wplyw ilosci lopat na modulacje fazy (0.5 m)');
xlabel('Czas [s]'); ylabel('Faza [rad]');
legend('2', '3', '4');
grid on;
