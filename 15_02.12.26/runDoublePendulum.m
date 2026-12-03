function runDoublePendulum()
    % init two pendulums
    p1 = DoublePendulum([pi/2, pi/2, 0, 0], 1.0, 1.0, 1.0, 1.0);
    p2 = DoublePendulum([pi/2, pi/2 + 0.001, 0, 0], 1.0, 1.0, 1.0, 2.0);
    
    dt = 0.01;
    num_steps = 1000;
    
    figure('Color', 'w');
    hold on;
    axis equal;
    grid on;
    xlim([-2.2 2.2]); ylim([-2.2 2.2]);
    title('Double Pendulum Simulation');
    
    hRod1 = plot(0, 0, 'b-o', 'LineWidth', 2, 'MarkerFaceColor', 'b');
    hRod2 = plot(0, 0, 'r-o', 'LineWidth', 2, 'MarkerFaceColor', 'r');
    hTrail1 = plot(0, 0, 'b-', 'Color', [0 0 1 0.3]);
    hTrail2 = plot(0, 0, 'r-', 'Color', [1 0 0 0.3]);
    
    for t = 1:num_steps
        pause(0.01)
        p1.stepRK4(dt);
        p2.stepRK4(dt);
        
        [x1_a, y1_a, x2_a, y2_a] = p1.getCartesian();
        [x1_b, y1_b, x2_b, y2_b] = p2.getCartesian();
        
        set(hRod1, 'XData', [0, x1_a, x2_a], 'YData', [0, y1_a, y2_a]);
        set(hRod2, 'XData', [0, x1_b, x2_b], 'YData', [0, y1_b, y2_b]);
        set(hTrail1, 'XData', p1.Trail(:,1), 'YData', p1.Trail(:,2));
        set(hTrail2, 'XData', p2.Trail(:,1), 'YData', p2.Trail(:,2));
        drawnow;
    end
end

