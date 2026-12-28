function [z, Z] = Z_from_S11_position(inputData, v, Z0)
%Z_FROM_S11_POSITION Plot the impedance as a function of position.
%   The TDR time is a round-trip time, therefore:
%       z = v*t/2
%   and the impedance is calculated from the linear S11 trace as:
%       Z(t) = Z0*(1 + S11(t))/(1 - S11(t))
%
%   Usage:
%       Z_from_S11_position
%       Z_from_S11_position('file.mat', v)
%       Z_from_S11_position('file.mat', v, 50)
%
%   The default plot range is 0 to 1 m.

    if nargin < 1 || isempty(inputData)
        inputData = '/home/nic/Documenti/Git_Uni/Lab_I/MatLab/4_Exp/2_4_S11_per_Z_chiusa_su_50_ohm.mat';
    end
    if nargin < 2 || isempty(v)
        v = 299792458;  % m/s; replace with the theoretical line velocity if known
    end
    if nargin < 3 || isempty(Z0)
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
        error('Z_from_S11_position:InvalidInput', ...
            'Input must be a MAT-file path or a dataStruct structure.');
    end

    if ~isfield(dataStruct, 'xaxis') || ~isfield(dataStruct, 'formattedData')
        error('Z_from_S11_position:MissingFields', ...
            'dataStruct must contain xaxis and formattedData.');
    end

    t = dataStruct.xaxis(:);
    Gamma = dataStruct.formattedData(:);  % linear S11, not dB
    if numel(t) ~= numel(Gamma)
        error('Z_from_S11_position:SizeMismatch', ...
            'xaxis and formattedData must have equal length.');
    end

    Z = Z0 .* (1 + Gamma) ./ (1 - Gamma);
    z = v .* t ./ 2;

    valid = isfinite(z) & isfinite(Z) & z >= 0 & z <= 1;

    figure('Color', 'w');
    plot(z(valid), Z(valid), 'r-', 'LineWidth', 1.5);
    grid on;
    xlim([0 1]);
    xlabel('position (m)');
    ylabel('Z(z) (\Omega)');
    title('Impedance as a function of position');
    set(gca, 'FontName', 'Helvetica', 'FontSize', 14, 'LineWidth', 1.2);
end
