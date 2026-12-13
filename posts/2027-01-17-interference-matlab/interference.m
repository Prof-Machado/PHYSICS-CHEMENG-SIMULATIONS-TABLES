lambda = 1;
d = 3.5;

theta = linspace(-pi / 2, pi / 2, 400001);
farField = twoSourceField(d, lambda, 1e4 * cos(theta), 1e4 * sin(theta), 0);
thetaPeaks = rad2deg(theta(islocalmax(abs(farField)) & theta >= 0))';
order = (0:numel(thetaPeaks) - 1)';
thetaExact = asind(order * lambda / d);
results = table(order, compose('%.4f', thetaPeaks), compose('%.4f', thetaExact), ...
    compose('%.1e', abs(thetaPeaks - thetaExact)));
results.Properties.VariableNames = {'Order m', 'Numerical', 'asin(m λ/d)', 'Abs. error'};
writetable(results, 'tabela.csv')

[x, y] = meshgrid(linspace(0, 24, 280), linspace(-9, 9, 210));
angles = [thetaExact; -thetaExact]';
figure('Color', 'w', 'Position', [100 100 600 450])
frames = 30;
for f = 1:frames
    imagesc(x(1, :), y(:, 1), real(twoSourceField(d, lambda, x, y, (f - 1) / frames)))
    hold on
    plot([0 * angles; 30 * cosd(angles)], [0 * angles; 30 * sind(angles)], ...
        'w--', 'LineWidth', 1.5)
    hold off
    axis xy equal
    axis([0 24 -9 9])
    caxis([-0.8 0.8])
    xlabel('x (cm)')
    ylabel('y (cm)')
    title('Two sources, \lambda = 1 cm, d = 3.5 cm')
    set(gca, 'FontSize', 14)
    [im, map] = rgb2ind(frame2im(getframe(gcf)), 16, 'nodither');
    if f == 1
        imwrite(im, map, 'animacao.gif', 'gif', 'LoopCount', Inf, 'DelayTime', 0.05)
    else
        imwrite(im, map, 'animacao.gif', 'gif', 'WriteMode', 'append', 'DelayTime', 0.05)
    end
end

function u = twoSourceField(d, lambda, x, y, t)
    r1 = hypot(x, y - d / 2);
    r2 = hypot(x, y + d / 2);
    u = exp(1i * 2 * pi * (r1 / lambda - t)) ./ sqrt(r1) + ...
        exp(1i * 2 * pi * (r2 / lambda - t)) ./ sqrt(r2);
end
