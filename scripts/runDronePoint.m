clear; clc; close all;

rpm = 600;
f_rot = rpm / 60; 
lambda = 0.5;

phi_deg = linspace(0, 400, 2000)'; 
t = deg2rad(phi_deg) / (2 * pi * f_rot); 
sigIn = ones(size(t)); 


figure;
hold on;
lengths = [0.25, 0.5, 1.0];
for l = lengths
    drone = Entities.Targets.DroneTgt([0 0 0], 0, 0, 1, 3, l, rpm);
    sig = drone.modulateSignal(sigIn, t, lambda, 0);
    plot(phi_deg, abs(sig), 'LineWidth', 1.5);
end
title('Wplyw dlugosci lopaty na amplitudę echa (3 lopaty)');
xlabel('Kat łopaty \phi [stopnie]'); ylabel('Amplituda');
legend('0.25 m', '0.5 m', '1.0 m');
grid on;
xlim([0 400]);

figure;
hold on;
blades_arr = [2, 3, 4];
for b = blades_arr
    drone = Entities.Targets.DroneTgt([0 0 0], 0, 0, 1, b, 0.5, rpm);
    sig = drone.modulateSignal(sigIn, t, lambda, 0);
    plot(phi_deg, abs(sig), 'LineWidth', 1.5);
end
title('Wpływ ilości łopat na amplitudę echa (długość = 0.5 m)');
xlabel('Kąt łopaty \phi [stopnie]'); ylabel('Amplituda');
legend('2 łopaty', '3 łopaty', '4 łopaty');
grid on;
xlim([0 400]);

figure;
hold on;
beta_deg = linspace(0, 360, 200); 
depths = zeros(size(beta_deg));
p_max = 0.5;

for i = 1:length(beta_deg)
    phi_bi = deg2rad(beta_deg(i)) / 2;
    depths(i) = 2 * p_max * cos(phi_bi); 
end
%%
plot(beta_deg, depths, 'LineWidth', 2);
plot(180, 0, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
plot(360, -2 * p_max, 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
text(160, 0.1, 'Przejście przez linię R_b (180\circ)', 'HorizontalAlignment', 'right', 'Color', 'r','FontSize',15);
text(350, -0.8, 'Odwrócenie fazy (360\circ)', 'HorizontalAlignment', 'right', 'Color', 'b','FontSize',15);

title('Głębokość modulacji \DeltaR w funkcji kąta bistatycznego \beta');
xlabel('Kąt bistatyczny \beta [stopnie]'); 
ylabel('\DeltaR_{max} [m]');
grid on;
xlim([0 360]);