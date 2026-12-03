function gamblersRuin()
    % game parameters
    start_money = 50;
    % absorbing markov chain
    goal_money = 100;
    p_win = 0.48;
    
    num_simulations = 1000;
    
    results = zeros(1, num_simulations);
    durations = zeros(1, num_simulations);
    
    for i = 1:num_simulations
        money = start_money;
        bets = 0;
        
        while money > 0 && money < goal_money
            if rand() < p_win
                money = money + 1;
            else
                money = money - 1;
            end
            bets = bets + 1;
        end
        
        if money == goal_money
            results(i) = 1;
        end
        durations(i) = bets;
    end
    
    win_rate = (sum(results) / num_simulations) * 100;
    fprintf('Empirical Win Rate: %.2f%%\n', win_rate);
    
    broke_durations = durations(results == 0);
    
    figure;
    histogram(broke_durations, 50, 'FaceColor', [0.8 0.2 0.2]);
    title('Number of Bets Before Going Bankrupt');
    xlabel('Total Bets Placed');
    ylabel('Frequency');
end