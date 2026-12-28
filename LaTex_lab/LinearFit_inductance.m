%% Linear fit of the exponential S11 response of an inductance
clear
clc
close all

addpath('/home/nic/Documenti/Git_Uni/Lab_I/MatLab')
S = load('/home/nic/Documenti/Git_Uni/Lab_I/MatLab/4_Exp/5_1_S11_nel_t.mat');
D = S.dataStruct;

t = D.xaxis(:);                 % seconds
S11 = real(D.formattedData(:)); % real time-domain S11

tStart = -0.8e-9;
tEnd = 3.5e-9;
valid = isfinite(t) & isfinite(S11) & ...
        t >= tStart & t <= tEnd & S11 > -0.98;
tFit = t(valid);
S11Fit = S11(valid);

if numel(tFit) < 3
    error('Not enough valid points in the selected fitting interval.');
end

% Equation (3): log((S11+1)/2) = -(t-t0)/tau
yFit = log((S11Fit + 1)/2);

% Linear fit: yFit = p*tFit + q
[p, unc_p, q, unc_q, rfactor] = regression3(tFit, yFit);
yModel = p*tFit + q;

Z0 = 50;                 % ohm
tau = -1/p;              % seconds
L = tau*Z0;              % henry

fprintf('Slope p       = %.6e 1/s\n', p);
fprintf('Intercept q   = %.6e\n', q);
fprintf('R^2           = %.6f\n', rfactor);
fprintf('tau           = %.6e s\n', tau);
fprintf('L             = %.6e H = %.6f nH\n', L, L*1e9);

figure('Color', 'w');
plot(tFit*1e9, yFit, 'ro', 'MarkerSize', 4);
hold on
plot(tFit*1e9, yModel, 'b-', 'LineWidth', 1.5);
grid on
box on
xlabel('time (ns)')
ylabel('ln((S_{11}+1)/2)')
legend('linearized data', 'linear fit', 'Location', 'best')
set(gca, 'FontName', 'Helvetica', 'FontSize', 14, 'LineWidth', 1.2)
