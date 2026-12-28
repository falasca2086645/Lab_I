function [z, s11] = S11_microstrip_stretta_position(v)
%S11_MICROSTRIP_STRETTA_POSITION Plot S11 versus position for the narrow microstrip.
%   z = v*t/2, because the TDR time is a round-trip time.
%   The MAT file contains linear S11 in dataStruct.formattedData.

    if nargin < 1 || isempty(v)
        v = 1.6e8;  % m/s
    end

    filename = '/home/nic/Documenti/Git_Uni/Lab_I/MatLab/4_Exp/3_2_Micro_stretta_tra_0_e_10_ns.mat';
    loaded = load(filename);
    if isfield(loaded, 'dataStruct')
        dataStruct = loaded.dataStruct;
    else
        names = fieldnames(loaded);
        dataStruct = loaded.(names{1});
    end

    if ~isfield(dataStruct, 'xaxis') || ~isfield(dataStruct, 'Real') || ...
            ~isfield(dataStruct, 'Imag')
        error('S11_microstrip_stretta_position:MissingFields', ...
            'The MAT file must contain xaxis, Real and Imag.');
    end

    t = dataStruct.xaxis(:);
    Gamma = dataStruct.Real(:) + 1i .* dataStruct.Imag(:);
    s11 = real(Gamma);
    z = v .* t ./ 2;

    valid = isfinite(z) & isfinite(s11) & z >= 0 & z <= 1;

    figure('Color', 'w');
    plot(z(valid), s11(valid), 'r-', 'LineWidth', 1.5);
    grid on;
    xlim([0 1]);
    xlabel('position (m)');
    ylabel('S_{11}(z)');
    title('S_{11} in funzione della posizione - microstriscia stretta');
    set(gca, 'FontName', 'Helvetica', 'FontSize', 14, 'LineWidth', 1.2);
end
