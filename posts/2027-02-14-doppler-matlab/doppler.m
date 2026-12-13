c = 340;
f = 4;

speeds = [0; 0.25; 0.5; 0.75] * c;
fAhead = zeros(size(speeds));
fBehind = zeros(size(speeds));
for i = 1:numel(speeds)
    [centers, radii] = wavefronts(c, speeds(i), f, 10, 20);
    fAhead(i) = c / mean(abs(diff(centers + radii)));
    fBehind(i) = c / mean(abs(diff(centers - radii)));
end
results = array2table(round([speeds / c, fAhead, f * c ./ (c - speeds), ...
    fBehind, f * c ./ (c + speeds)], 4));
results.Properties.VariableNames = {'v/c', 'Ahead', 'f c/(c-v)', 'Behind', 'f c/(c+v)'};
writetable(results, 'tabela.csv')

v = 0.5 * c;
phi = linspace(0, 2 * pi, 120);
figure('Color', 'w', 'Position', [100 100 600 450])
frames = 40;
for k = 1:frames
    t = 10 + (k - 1) / (f * frames);
    [centers, radii] = wavefronts(c, v, f, t, 20);
    x = (centers - v * t) + radii * cos(phi);
    plot(x', (radii * sin(phi))', 'Color', [0 0.45 0.74], 'LineWidth', 1.5)
    hold on
    plot(0, 0, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r')
    hold off
    axis equal
    axis([-600 400 -375 375])
    xlabel('x - vt (m)')
    ylabel('y (m)')
    title('Source at v = 0.5c, f = 4 Hz')
    set(gca, 'FontSize', 14)
    [im, map] = rgb2ind(frame2im(getframe(gcf)), 16, 'nodither');
    if k == 1
        imwrite(im, map, 'animacao.gif', 'gif', 'LoopCount', Inf, 'DelayTime', 0.06)
    else
        imwrite(im, map, 'animacao.gif', 'gif', 'WriteMode', 'append', 'DelayTime', 0.06)
    end
end

function [centers, radii] = wavefronts(c, v, f, t, count)
    emitted = floor(t * f) / f - (0:count - 1)' / f;
    centers = v * emitted;
    radii = c * (t - emitted);
end
