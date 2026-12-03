function runGeneticAlgorithm()
    % 2D schwefel function: global minimum at (420.96, 420.96)
    % unless properly initialized the algorithm might get stuck at a local
    % minimum
    schwefel = @(x, y) 418.9829*2 - (x.*sin(sqrt(abs(x))) + y.*sin(sqrt(abs(y))));
    
    ga = GeneticOptimizer(schwefel, 60, [-500, 500], 0.15);
    
    [X, Y] = meshgrid(linspace(-500, 500, 100));
    figure('Color', 'w');
    hold on;
    contourf(X, Y, schwefel(X, Y), 25, 'LineColor', 'none');
    colormap('parula');
    colorbar;
    hPop = scatter(ga.Population(:,1), ga.Population(:,2), 30, 'r', 'filled', 'MarkerEdgeColor', 'w');
    
    for gen = 1:250
        ga.evolveGeneration();
        set(hPop, 'XData', ga.Population(:,1), 'YData', ga.Population(:,2));
        title(sprintf('Genetic Algorithm - Gen %d (Best Cost: %.2f)', gen, ga.BestCost));
        drawnow;
        pause(0.03);
    end
end