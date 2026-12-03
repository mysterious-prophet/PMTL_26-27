function runNBodyGravity()
    % stable 3-body 8 orbit
    pos0 = [-0.97000436,  0.24308753;
             0.97000436, -0.24308753;
             0.0,         0.0];
    vel0 = [ 0.46620368,  0.43236573;
             0.46620368,  0.43236573;
            -0.93240737, -0.86473146];
    masses = [1; 1; 1];
    
    sys = NBodySystem(pos0, vel0, masses, 1.0);
    
    % bodies' interaction subplot
    figure('Color', 'w', 'Position', [100 100 950 420]);
    subplot(1, 2, 1);
    hold on;
    axis equal;
    grid on;
    xlim([-1.5 1.5]);
    ylim([-1.0 1.0]);
    hBodies = scatter(sys.Pos(:,1), sys.Pos(:,2), 80, 'b', 'filled');
    hTrails = plot(nan, nan, 'k-', 'Color', [0 0 0 0.25]);
    title('3-Body 8 Orbit');
    
    % energy subplot
    subplot(1, 2, 2);
    hold on;
    grid on;
    hEnergy = plot(nan, nan, 'r-', 'LineWidth', 1.5);
    title('Total Mechanical Energy (K + U)');
    xlabel('Step');
    ylabel('Energy');
    
    dt = 0.01;
    trail_x = [];
    trail_y = [];
    for step = 1:1000
        sys.stepVerlet(dt);
        trail_x = [trail_x; sys.Pos(:,1); nan];
        trail_y = [trail_y; sys.Pos(:,2); nan];
        
        if mod(step, 5) == 0
            set(hBodies, 'XData', sys.Pos(:,1), 'YData', sys.Pos(:,2));
            set(hTrails, 'XData', trail_x, 'YData', trail_y);
            set(hEnergy, 'XData', 1:length(sys.EnergyHistory), 'YData', sys.EnergyHistory);
            pause(0.02);
            drawnow;
        end
    end
end