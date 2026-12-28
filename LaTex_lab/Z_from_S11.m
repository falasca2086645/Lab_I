function [t, Z] = Z_from_S11(inputData, Z0)
%Z_FROM_S11 Calculate and plot Z(t) from a linear time-domain S11 trace.
%   S11(t) is used directly as Gamma(t):
%       Z(t) = Z0 * (1 + S11(t)) / (1 - S11(t))
%   No dB conversion is performed.

if nargin < 1 || isempty(inputData)
    inputData = '/home/nic/Documenti/Git_Uni/Lab_I/MatLab/4_Exp/2_4_S11_per_Z_chiusa_su_50_ohm.mat';
end
if nargin < 2 || isempty(Z0)
    Z0 = 50;
end

if ischar(inputData) || isstring(inputData)
    loaded = load(inputData);
    if isfield(loaded, 'dataStruct')
        dataStruct = loaded.dataStruct;
    else
        names = fieldnames(loaded);
        dataStruct = loaded.(names{1});
    end
elseif isstruct(inputData)
    dataStruct = inputData;
else
    error('Z_from_S11:InvalidInput', ...
        'Input must be a MAT-file path or a dataStruct structure.');
end

if ~isfield(dataStruct, 'xaxis') || ~isfield(dataStruct, 'formattedData')
    error('Z_from_S11:MissingFields', ...
        'dataStruct must contain xaxis and formattedData.');
end

t = dataStruct.xaxis(:);
Gamma = dataStruct.formattedData(:);  % linear S11, not dB
if numel(t) ~= numel(Gamma)
    error('Z_from_S11:SizeMismatch', ...
        'xaxis and formattedData must have equal length.');
end

Z = Z0 .* (1 + Gamma) ./ (1 - Gamma);

figure('Color', 'w');
plot(t * 1e9, Z, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('time (ns)');
ylabel('Z(t) (\Omega)');
title('Impedance from linear S_{11}(t)');
set(gca, 'FontName', 'Helvetica', 'FontSize', 14, 'LineWidth', 1.2);
end
