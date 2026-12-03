function runValueVsHandle()
    N = 100;
    initial_spike = zeros(1, N);
    % heat pulse
    initial_spike(45:55) = 100;
    
    % both objects with identical starting states
    valSolver = ValueHeatGrid(initial_spike, 0.2);
    hdlSolver = HandleHeatGrid(initial_spike, 0.2);

    for step = 1:200
        % calling without output assignment, value obj. discards changes
        % if not reassigned
        % valSolver.diffuseStep();
        
        % correct value class usage
        valSolver = valSolver.diffuseStep();
        
        % correct handle class usage (modifies data in-place in memory)
        hdlSolver.diffuseStep();
    end
    
    figure('Color', 'w');
    hold on;
    grid on;
    plot(initial_spike, 'k--', 'LineWidth', 1.5, 'DisplayName', 'Initial State');
    plot(valSolver.Temperature, 'b-', 'LineWidth', 3, 'DisplayName', 'Value Class State');
    plot(hdlSolver.Temperature, 'r:', 'LineWidth', 3, 'DisplayName', 'Handle Class State');
    title('Value vs. Handle Class State Persistence');
    xlabel('Grid Index');
    ylabel('Temperature');
    legend('Location', 'best');
end

