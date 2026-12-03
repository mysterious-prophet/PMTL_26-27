function multiArmedBandit()
    % 5 slot machines with hidden, unknown true win probabilities
    % machine 3 is the best
    true_probs = [0.2, 0.5, 0.75, 0.3, 0.4];
    num_machines = length(true_probs);
    
    num_pulls = 1000;
    % 10 % of the time, explore randomly. 90 % of the time, exploit the best
    epsilon = 0.1;
    
    Q = zeros(1, num_machines);
    N = zeros(1, num_machines);
    reward_history = zeros(1, num_pulls);
    
    for i = 1:num_pulls
        % random explore or choose best
        if rand() < epsilon
            choice = randi(num_machines);
        else
            [~, choice] = max(Q);
        end
        
        % reward
        if rand() < true_probs(choice)
            reward = 1;
        else
            reward = 0;
        end
        
        % update knowledge
        N(choice) = N(choice) + 1;
        Q(choice) = Q(choice) + (1 / N(choice)) * (reward - Q(choice));
        
        reward_history(i) = reward;
    end
    
    disp('Final Estimated Probabilities:');
    disp(Q);
    disp('Number of times each machine was pulled:');
    disp(N);
    
    % plot cumulative reward
    figure;
    plot(1:num_pulls, cumsum(reward_history), 'LineWidth', 2);
    title('Multi-Armed Bandit Cumulative Reward (Epsilon-Greedy)');
    xlabel('Number of Pulls');
    ylabel('Total Wins');
    grid on;
end