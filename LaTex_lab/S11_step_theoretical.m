function [t, S11measured, S11theory] = S11_step_theoretical(t0, L, Z0, tStart, tEnd)
%S11_STEP_THEORETICAL Compare measured and theoretical S11 step responses.
%   S11(t) = 2*exp(-(t-t0)/tau) - 1
%   tau = L/Z0
%
%   Default values:
%       L  = 52.57 nH
%       Z0 = 50 ohm
%       t0 = -1.13857 ns

    if nargin < 1 || isempty(t0)
        t0 = -1.13857e-9;
    end
    if nargin < 2 || isempty(L)
        L = 52.57e-9;
    end
    if nargin < 3 || isempty(Z0)
        Z0 = 50;
    end

    tau = L / Z0;

    % Use the time range of the measured trace for an easy comparison.mo
    measured = load('/home/nic/Documenti/Git_Uni/Lab_I/MatLab/4_Exp/5_1_S11_nel_t.mat');
    D = measured.dataStruct;
    t = D.xaxis(:);
    S11measured = real(D.formattedData(:));

    if nargin < 4 || isempty(tStart)
        tStart = t0;
    end
    if nargin < 5 || isempty(tEnd)
        tEnd = 3.5e-9;
    end

    valid = isfinite(t) & isfinite(S11measured) & ...
        t >= tStart & t <= tEnd;
    t = t(valid);
    S11measured = S11measured(valid);

    S11theory = 2 .* exp(-(t - t0) ./ tau) - 1;

    ax = gca;
    hold(ax, 'on');
    plot(ax, t*1e9, S11measured, 'r-', 'LineWidth', 1.5, ...
        'DisplayName', 'misura');
    plot(ax, t*1e9, S11theory, 'b--', 'LineWidth', 1.5, ...
        'DisplayName', 'teoria');
    grid on;
    xlabel(ax, 'time (ns)');
    ylabel(ax, 'S_{11}(t)');
    legend(ax, 'misurato', 'teorico con L misurato', 'Location', 'best');
    set(ax, 'FontName', 'Helvetica', 'FontSize', 14, 'LineWidth', 1.2);
end
