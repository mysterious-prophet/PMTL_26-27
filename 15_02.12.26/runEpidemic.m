function runEpidemic()
    num_agents = 500;
    num_infected = 5;
    box_size = 150;
    days = 2*365;

    sim = EpidemicModel(num_agents, num_infected, box_size);
    
    figure('Color', 'w', 'Position', [100 100 950 420]);
    
    % movement subplot
    subplot(1, 2, 1);
    hold on;
    axis equal;
    xlim([0 box_size]);
    ylim([0 box_size]);
    hS = scatter(nan, nan, 20, 'b', 'filled');
    hI = scatter(nan, nan, 25, 'r', 'filled');
    hR = scatter(nan, nan, 20, 'g', 'filled');
    hD = scatter(nan, nan, 30, 'k', 'x', 'LineWidth', 1.5);
    title('Epidemic Simulation');
    
    % history subplot
    subplot(1, 2, 2);
    hold on;
    grid on;
    hLineS = plot(nan, nan, 'b-', 'LineWidth', 2, 'DisplayName', 'Susceptible');
    hLineI = plot(nan, nan, 'r-', 'LineWidth', 2, 'DisplayName', 'Infected');
    hLineR = plot(nan, nan, 'g-', 'LineWidth', 2, 'DisplayName', 'Recovered');
    hLineD = plot(nan, nan, 'k-', 'LineWidth', 2, 'DisplayName', 'Deceased');
    legend('Location', 'best');
    xlabel('Day');
    ylabel('Population');
    ylim([0 num_agents+floor(num_agents*0.05)]);
    
    for day = 1:days
        sim.step();
        
        set(hS, 'XData', sim.Pos(sim.State==0, 1), 'YData', sim.Pos(sim.State==0, 2));
        set(hI, 'XData', sim.Pos(sim.State==1, 1), 'YData', sim.Pos(sim.State==1, 2));
        set(hR, 'XData', sim.Pos(sim.State==2, 1), 'YData', sim.Pos(sim.State==2, 2));
        set(hD, 'XData', sim.Pos(sim.State==3, 1), 'YData', sim.Pos(sim.State==3, 2));
        
        t = 1:size(sim.History, 1);
        set(hLineS, 'XData', t, 'YData', sim.History(:,1));
        set(hLineI, 'XData', t, 'YData', sim.History(:,2));
        set(hLineR, 'XData', t, 'YData', sim.History(:,3));
        set(hLineD, 'XData', t, 'YData', sim.History(:,4));
        pause(0.02);
        drawnow;
        
        if sim.History(end, 2) == 0
            break;
        end
    end
end