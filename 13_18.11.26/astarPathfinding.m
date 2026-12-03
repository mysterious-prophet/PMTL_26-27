function astarPathfinding()

    % terrain grid size
    grid_size = 100;
    
    % gen. raw noise and smooth it using a 2D convolution kernel
    raw_noise = rand(grid_size, grid_size);
    kernel = ones(5) / 25; 
    smoothed_terrain = conv2(raw_noise, kernel, 'same');
    
    % normalize terrain to a cost range [1, 10]
    min_t = min(smoothed_terrain(:));
    max_t = max(smoothed_terrain(:));
    cost_map = 1 + 9 * (smoothed_terrain - min_t) / (max_t - min_t);
    
    % add random impassable obstacles (15 % density)
    obstacles = rand(grid_size, grid_size) < 0.15;
    cost_map(obstacles) = Inf;
    
    % dynamically assign start and goal ensuring they are not on obstacles
    [valid_r, valid_c] = find(cost_map < Inf);
    rand_indices = randperm(length(valid_r), 2);
    
    start_node = [valid_r(rand_indices(1)), valid_c(rand_indices(1))];
    goal_node  = [valid_r(rand_indices(2)), valid_c(rand_indices(2))];
    
    % visualization Setup
    figure('Color', 'w');
    hold on;
    imagesc(cost_map);
    colormap('turbo');
    colorbar;
    plot(start_node(2), start_node(1), 'go', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
    plot(goal_node(2), goal_node(1), 'rs', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
    axis equal tight;
    title('A* Navigation on Generated Terrain');
    
    
    % 8-way movement and costs
    directions = [-1  0;  1  0;  0 -1;  0  1; ...
                  -1 -1; -1  1;  1 -1;  1  1];
    step_costs = [1, 1, 1, 1, sqrt(2), sqrt(2), sqrt(2), sqrt(2)];
    
    % init costs
    g_score = inf(grid_size, grid_size);
    f_score = inf(grid_size, grid_size);
    g_score(start_node(1), start_node(2)) = 0;
    
    % init heuristic
    calc_h = @(r, c) sqrt((r - goal_node(1))^2 + (c - goal_node(2))^2);
    f_score(start_node(1), start_node(2)) = calc_h(start_node(1), start_node(2));
    
    % available set
    open_set = false(grid_size, grid_size);
    open_set(start_node(1), start_node(2)) = true;
    
    % path reconsruction init
    came_from_r = zeros(grid_size, grid_size);
    came_from_c = zeros(grid_size, grid_size);
    
    while any(open_set(:))
        % find node in open_set with lowest f_score
        f_open = f_score;
        f_open(~open_set) = Inf;
        [~, min_idx] = min(f_open(:));
        [curr_r, curr_c] = ind2sub([grid_size, grid_size], min_idx);
        
        % break upon reaching goal
        if curr_r == goal_node(1) && curr_c == goal_node(2)
            break;
        end
        
        open_set(curr_r, curr_c) = false;
        
        % check 8 neighbors
        for i = 1:8
            nr = curr_r + directions(i, 1);
            nc = curr_c + directions(i, 2);
            
            % boundary check and obstacle check
            if nr >= 1 && nr <= grid_size && nc >= 1 && nc <= grid_size && cost_map(nr, nc) ~= Inf
                
                % terrain cost is multiplied by the geometric step length
                movement_cost = cost_map(nr, nc) * step_costs(i);
                tentative_g = g_score(curr_r, curr_c) + movement_cost;
                
                if tentative_g < g_score(nr, nc)
                    came_from_r(nr, nc) = curr_r;
                    came_from_c(nr, nc) = curr_c;
                    g_score(nr, nc) = tentative_g;
                    f_score(nr, nc) = tentative_g + calc_h(nr, nc);
                    open_set(nr, nc) = true;
                end
            end
        end
    end
    
    % reconstruct path
    path_r = goal_node(1);
    path_c = goal_node(2);
    
    cr = goal_node(1);
    cc = goal_node(2);
    
    % protect against unreachable goals
    if came_from_r(cr, cc) ~= 0 || (cr == start_node(1) && cc == start_node(2))
        while cr ~= start_node(1) || cc ~= start_node(2)
            pr = came_from_r(cr, cc);
            pc = came_from_c(cr, cc);
            path_r = [pr, path_r]; 
            path_c = [pc, path_c]; 
            cr = pr;
            cc = pc;
        end
        
        % plotting
        plot(path_c, path_r, 'w-', 'LineWidth', 2.5);
        disp('Path found!');
    else
        disp('Target is unreachable due to surrounding obstacles!');
    end
end