function runSimulatedAnnealing()
    % Ackley's function, global minimum is 0 at (0,0)
    ackley = @(x, y) -20*exp(-0.2*sqrt(0.5*(x.^2 + y.^2))) ...
                     - exp(0.5*(cos(2*pi*x) + cos(2*pi*y))) + exp(1) + 20;
                 
    % init optimizer starting far from origin at [-4, 4], T0 = 10, cooling = 0.995
    optimizer = SimulatedAnnealer(ackley, [-4.5, 4.2], 10.0, 0.995);
    
    % contour plot
    [X, Y] = meshgrid(linspace(-5, 5, 100));
    figure('Color', 'w');
    hold on;
    contourf(X, Y, ackley(X, Y), 25, 'LineColor', 'none');
    colormap('turbo');
    colorbar;
    
    % run annealing steps
    for step = 1:1500
        optimizer.step();
    end
    
    % plot trajectory and best solution
    plot(optimizer.History(:,1), optimizer.History(:,2), 'w-', 'LineWidth', 1);
    plot(optimizer.BestPos(1), optimizer.BestPos(2), 'r*', 'MarkerSize', 15, 'LineWidth', 2);
    title(sprintf('OOP Simulated Annealing (Best Cost: %.4f)', optimizer.BestCost));
end