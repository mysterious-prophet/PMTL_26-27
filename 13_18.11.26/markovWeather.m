function markovWeather()
    % state 1 = sunny, state 2 = rainy
    % transition matrix P: P(i,j) is probability of moving from state i to state j
    % [ P(sun->sun), P(sun->rain) ]
    % [ P(rain->sun), P(rain->rain) ]
    transition_matrix = [0.8, 0.2; 
                         0.4, 0.6];
                         
    save('weather_model.mat', 'transition_matrix');
    
    % load data from .mat
    data = load('weather_model.mat');
    P = data.transition_matrix;
    
    % init simulation
    num_days = 30;
    states = zeros(1, num_days);
    states(1) = 1;

    for i = 2:num_days
        r = rand();
        prev_state = states(i-1);
        
        if prev_state == 1
            if r < P(1, 2)
                states(i) = 2;
            else
                states(i) = 1;
            end
        else % prev_state == 2
            if r < P(2, 1)
                states(i) = 1;
            else
                states(i) = 2;
            end
        end
    end
    
    weather_log = strings(num_days, 1);
    for i = 1:num_days
        if states(i) == 1
            weather_log(i) = sprintf('Day %d: Sunny', i);
        else
            weather_log(i) = sprintf('Day %d: Rainy', i);
        end
    end
    
    writelines(weather_log, 'forecast.txt');
    disp('Simulated forecast exported to forecast.txt');
end