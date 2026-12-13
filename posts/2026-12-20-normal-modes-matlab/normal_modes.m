N = 5;
k = 1;
m = 1;

[omega, modes] = normalModes(N, k, m);
omegaExact = 2 * sqrt(k / m) * sin((1:N)' * pi / (2 * (N + 1)));
results = table((1:N)', compose('%.6f', omega), compose('%.6f', omegaExact), ...
    compose('%.1e', abs(omega - omegaExact)));
results.Properties.VariableNames = {'Mode n', 'Numerical', 'Analytical', 'Abs. error'};
writetable(results, 'tabela.csv')

figure('Color', 'w', 'Position', [100 100 600 450])
frames = 48;
for f = 1:frames
    x = (1:N)' + 0.35 * modes / max(abs(modes(:))) * cos(2 * pi * (f - 1) / frames);
    plot([zeros(1, N); x; (N + 1) * ones(1, N)], repmat(1:N, N + 2, 1), 'LineWidth', 2)
    hold on
    plot(x, repmat(1:N, N, 1), 'ko', 'MarkerSize', 12, 'MarkerFaceColor', [0.3 0.3 0.3])
    xline([0 N + 1], 'k', 'LineWidth', 5)
    hold off
    axis([-0.3 N + 1.3 0.4 N + 0.6])
    xlabel('Position (equilibrium spacings)')
    ylabel('Mode n')
    title('Normal modes of 5 coupled masses')
    set(gca, 'FontSize', 14)
    [im, map] = rgb2ind(frame2im(getframe(gcf)), 64);
    if f == 1
        imwrite(im, map, 'animacao.gif', 'gif', 'LoopCount', Inf, 'DelayTime', 0.06)
    else
        imwrite(im, map, 'animacao.gif', 'gif', 'WriteMode', 'append', 'DelayTime', 0.06)
    end
end

function [omega, modes] = normalModes(N, k, m)
    K = k * (2 * eye(N) - diag(ones(N - 1, 1), 1) - diag(ones(N - 1, 1), -1));
    [modes, lambda] = eig(K / m);
    [omega, order] = sort(sqrt(diag(lambda)));
    modes = modes(:, order) .* sign(modes(1, order));
end
