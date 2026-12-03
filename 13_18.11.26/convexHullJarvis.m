function convexHullJarvis()
    % generate 50 random 2D points to act as dataset
    num_points = 50;
    pts = rand(num_points, 2) * 100;
    
    % find the leftmost point to start the hull
    [~, start_idx] = min(pts(:, 1));
    
    figure; 
    hold on; 
    grid on;
    scatter(pts(:,1), pts(:,2), 30, 'k', 'filled');
    plot(pts(start_idx, 1), pts(start_idx, 2), 'ro', 'MarkerSize', 8, 'LineWidth', 2);
    title('Gift Wrapping Convex Hull');

    % init hull indices
    hull_indices = start_idx;
    current_p = start_idx;
    
    while true
        next_p = 1;
        if current_p == 1
            next_p = 2;
        end
        
        % check the point with cross product, z component
        for i = 1:num_points
            cp = (pts(next_p,1) - pts(current_p,1)) * (pts(i,2) - pts(current_p,2)) ...
               - (pts(next_p,2) - pts(current_p,2)) * (pts(i,1) - pts(current_p,1));
               
            if cp > 0
                next_p = i;
            end
        end
        
        hull_indices = [hull_indices, next_p]; 
        current_p = next_p;
        
        if current_p == start_idx
            break;
        end
    end
    
    plot(pts(hull_indices, 1), pts(hull_indices, 2), 'r-', 'LineWidth', 2);
    
    writematrix(pts(hull_indices, :), 'hull_boundary.csv');
    disp('Boundary calculated and exported');
end