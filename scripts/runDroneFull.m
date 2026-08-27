clear; clc; close all;

fs = 8e6;
t = (0:fs-1)' / fs;
lambda = 0.5;
sigIn = ones(size(t)); 

figure('Name', 'Analiza Mikrodopplera');

subplot(3, 1, 1);
hold on;
lengths = [0.25, 0.5, 1.0];
disp("Simulating Lengths");

for l = lengths
    drone = Entities.Targets.DroneTgt([0 0 0], 0, 0, 1, 3, l, 600);
    sig = drone.modulateSignal(sigIn, t, lambda, 0);
    plot(t, abs(sig));
end
title('Wplyw dlugosci lopaty na modulacje fazy (3 lopaty)');
xlabel('Czas [s]'); ylabel('Faza [rad]');
legend('0.25 m', '0.5 m', '1.0 m');
grid on;

subplot(3, 1, 2);
hold on;
blades_arr = [2, 3, 4];
disp("Simulating number of blades");

for b = blades_arr
    drone = Entities.Targets.DroneTgt([0 0 0], 0, 0, 1, b, 0.5, 600);
    sig = drone.modulateSignal(sigIn, t, lambda, 0);
    plot(t, abs(sig));
end
title('Wplyw ilosci lopat na modulacje fazy (0.5 m)');
xlabel('Czas [s]'); ylabel('Faza [rad]');
legend('2', '3', '4');
grid on;

subplot(3, 1, 3);
hold on;
beta_deg = linspace(0, 180, 100); 
depths = zeros(size(beta_deg));
p_max = 0.5;
disp("Simulating bistatic angle");
for i = 1:length(beta_deg)
    phi_bi = deg2rad(beta_deg(i)) / 2;
    depths(i) = 2 * p_max * cos(phi_bi); 
end
plot(beta_deg, depths, 'LineWidth', 2);
title('Glebokosc modulacji (zmiana drogi) w funkcji kata bistatycznego');
xlabel('Kat bistatyczny \beta [stopnie]'); 
ylabel('Maksymalna roznica drogi \Delta R [m]');
grid on;