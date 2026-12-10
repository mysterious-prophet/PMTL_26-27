classdef AStarStudioApp < handle
    properties
        Fig
        Ax
        GridSize = 50
        CostMap
        % set start and goal
        StartNode = [5, 5]
        GoalNode = [45, 45]
        HImg
        HStart
        HGoal
        HPath
        DropMode
        SlDensity
        LblStatus
    end
    
    methods
        function obj = AStarStudioApp()
            obj.Fig = uifigure('Name', 'Interactive A* Algorithm', 'Position', [80 80 950 620]);
            gl = uigridlayout(obj.Fig, [1, 2]);
            % left column 240 px, right variable width
            gl.ColumnWidth = {240, '1x'};
            
            % left control sidebar
            ctrl = uigridlayout(gl, [10, 1]);
            ctrl.RowHeight = {22, 32, 22, 45, 35, 35, 38, 35, 35, '1x'};
            
            uilabel(ctrl, 'Text', 'Click Tool:');
            obj.DropMode = uidropdown(ctrl, 'Items', {'Draw Wall', 'Erase Wall', 'Set Start', 'Set Goal'});
            
            uilabel(ctrl, 'Text', 'Random Obstacle Density:');
            obj.SlDensity = uislider(ctrl, 'Limits', [0 0.4], 'Value', 0.15);
            
            uibutton(ctrl, 'Text', 'Generate Random Terrain', 'ButtonPushedFcn', @(~,~) obj.generateTerrain());
            uibutton(ctrl, 'Text', 'Clear All Walls', 'ButtonPushedFcn', @(~,~) obj.onClearWalls());
            uibutton(ctrl, 'Text', 'Run A* Pathfinding', 'BackgroundColor', [0.2 0.55 0.9], ...
                'FontColor', 'w', 'FontWeight', 'bold', 'ButtonPushedFcn', @(~,~) obj.onSolve());
            uibutton(ctrl, 'Text', 'Save Map', 'ButtonPushedFcn', @(~,~) obj.onSaveMap());
            uibutton(ctrl, 'Text', 'Load Map', 'ButtonPushedFcn', @(~,~) obj.onLoadMap());
            
            obj.LblStatus = uilabel(ctrl, 'Text', 'Click the map to edit, then run A*', ...
                'WordWrap', 'on', 'VerticalAlignment', 'top');
            
            % right interactive canvas
            obj.Ax = uiaxes(gl);
            hold(obj.Ax, 'on');
            axis(obj.Ax, 'equal', 'tight');
            set(obj.Ax, 'YDir', 'reverse');
            colormap(obj.Ax, [0.12 0.12 0.12; turbo(256)]);
            colorbar(obj.Ax);
            clim(obj.Ax, [0 10]);
            title(obj.Ax, 'Click Cells to Edit Terrain / Obstacles');
            disableDefaultInteractivity(obj.Ax);
            
            obj.HImg = imagesc(obj.Ax, ones(obj.GridSize), 'ButtonDownFcn', @(~,~) obj.onMapClick());
            obj.HPath = plot(obj.Ax, nan, nan, 'w-', 'LineWidth', 2.5, 'PickableParts', 'none');
            obj.HStart = plot(obj.Ax, nan, nan, 'go', 'MarkerSize', 9, 'MarkerFaceColor', 'g', 'PickableParts', 'none');
            obj.HGoal = plot(obj.Ax, nan, nan, 'rs', 'MarkerSize', 9, 'MarkerFaceColor', 'r', 'PickableParts', 'none');
            
            obj.generateTerrain();
        end
        
        function generateTerrain(obj)
            % create a random terrain and smooth it with 2D convolution
            raw = rand(obj.GridSize);
            smooth = conv2(raw, ones(5)/25, 'same');
            base_terrain = 1 + 9 * (smooth - min(smooth(:))) / (max(smooth(:)) - min(smooth(:)));
            
            obj.CostMap = base_terrain;
            obj.CostMap(rand(obj.GridSize) < obj.SlDensity.Value) = Inf;
            
            % 3x3 obstacle free zone around start and goal
            for node = {obj.StartNode, obj.GoalNode}
                r = node{1}(1);
                c = node{1}(2);
                r_idx = max(1, r-1):min(obj.GridSize, r+1);
                c_idx = max(1, c-1):min(obj.GridSize, c+1);
                obj.CostMap(r_idx, c_idx) = base_terrain(r_idx, c_idx);
            end
            
            set(obj.HPath, 'XData', nan, 'YData', nan);
            obj.refreshMap();
        end
        
        % set wall to cost 1, refresh
        function onClearWalls(obj)
            obj.CostMap(isinf(obj.CostMap)) = 1;
            set(obj.HPath, 'XData', nan, 'YData', nan);
            obj.refreshMap();
        end
        
        % refresh map, set display of walls to 0 from inf
        function refreshMap(obj)
            display_map = obj.CostMap;
            display_map(isinf(display_map)) = 0;
            obj.HImg.CData = display_map;

            set(obj.HStart, 'XData', obj.StartNode(2), 'YData', obj.StartNode(1));
            set(obj.HGoal, 'XData', obj.GoalNode(2), 'YData', obj.GoalNode(1));
            drawnow limitrate;
        end
        
        function onMapClick(obj)
            % get current click point
            pt = obj.Ax.CurrentPoint;
            c = max(1, min(obj.GridSize, round(pt(1, 1))));
            r = max(1, min(obj.GridSize, round(pt(1, 2))));
            
            % choose from drop down values
            switch obj.DropMode.Value
                case 'Draw Wall'
                    if ~isequal([r, c], obj.StartNode) && ~isequal([r, c], obj.GoalNode)
                        obj.CostMap(r, c) = Inf;
                    end
                case 'Erase Wall'
                    obj.CostMap(r, c) = 1;
                case 'Set Start'
                    if isinf(obj.CostMap(r, c))
                        obj.LblStatus.Text = 'Cannot place Start on an obstacle!';
                        return;
                    end
                    obj.StartNode = [r, c];
                case 'Set Goal'
                    if isinf(obj.CostMap(r, c))
                        obj.LblStatus.Text = 'Cannot place Goal on an obstacle!';
                        return;
                    end
                    obj.GoalNode = [r, c];
            end
            set(obj.HPath, 'XData', nan, 'YData', nan);
            obj.refreshMap();
        end
        
        % A* implementation from class 13
        function onSolve(obj)
            N = obj.GridSize;
            dirs = [-1 0; 1 0; 0 -1; 0 1; -1 -1; -1 1; 1 -1; 1 1];
            step_costs = [1, 1, 1, 1, sqrt(2), sqrt(2), sqrt(2), sqrt(2)];
            
            g_score = inf(N, N);
            f_score = inf(N, N);
            g_score(obj.StartNode(1), obj.StartNode(2)) = 0;
            
            calc_h = @(r, c) sqrt((r - obj.GoalNode(1))^2 + (c - obj.GoalNode(2))^2);
            f_score(obj.StartNode(1), obj.StartNode(2)) = calc_h(obj.StartNode(1), obj.StartNode(2));
            
            open_set = false(N, N);
            open_set(obj.StartNode(1), obj.StartNode(2)) = true;
            came_r = zeros(N, N);
            came_c = zeros(N, N);
            
            while any(open_set(:))
                f_open = f_score;
                f_open(~open_set) = Inf;
                [~, min_idx] = min(f_open(:));
                [cr, cc] = ind2sub([N, N], min_idx);
                
                if cr == obj.GoalNode(1) && cc == obj.GoalNode(2)
                    break;
                end
                open_set(cr, cc) = false;
                
                for i = 1:8
                    nr = cr + dirs(i, 1);
                    nc = cc + dirs(i, 2);
                    if nr >= 1 && nr <= N && nc >= 1 && nc <= N && ~isinf(obj.CostMap(nr, nc))
                        tent_g = g_score(cr, cc) + obj.CostMap(nr, nc) * step_costs(i);
                        if tent_g < g_score(nr, nc)
                            came_r(nr, nc) = cr;
                            came_c(nr, nc) = cc;
                            g_score(nr, nc) = tent_g;
                            f_score(nr, nc) = tent_g + calc_h(nr, nc);
                            open_set(nr, nc) = true;
                        end
                    end
                end
            end
            
            cr = obj.GoalNode(1);
            cc = obj.GoalNode(2);
            if came_r(cr, cc) ~= 0 || isequal(obj.StartNode, obj.GoalNode)
                path_r = cr; path_c = cc;
                while cr ~= obj.StartNode(1) || cc ~= obj.StartNode(2)
                    pr = came_r(cr, cc);
                    pc = came_c(cr, cc);
                    path_r = [pr, path_r];
                    path_c = [pc, path_c];
                    cr = pr; cc = pc;
                end
                set(obj.HPath, 'XData', path_c, 'YData', path_r);
                obj.LblStatus.Text = sprintf('Path found! Steps: %d | Total Cost: %.2f', ...
                    length(path_r) - 1, g_score(obj.GoalNode(1), obj.GoalNode(2)));
            else
                set(obj.HPath, 'XData', nan, 'YData', nan);
                obj.LblStatus.Text = 'Target is unreachable!';
            end
        end
        
        % save map .csv
        function onSaveMap(obj)
            [file, path] = uiputfile('custom_terrain.csv', 'Save Terrain Map');
            if isequal(file, 0), return; end

            writematrix(obj.CostMap, fullfile(path, file));
        end
        
        % load map from .csv
        function onLoadMap(obj)
            [file, path] = uigetfile('*.csv', 'Load Terrain Map');
            if isequal(file, 0), return; end

            loaded = readmatrix(fullfile(path, file));
            if isequal(size(loaded), [obj.GridSize, obj.GridSize])
                obj.CostMap = loaded;
                set(obj.HPath, 'XData', nan, 'YData', nan);
                obj.refreshMap();
            else
                uialert(obj.Fig, sprintf('Map must be %dx%d.', obj.GridSize, obj.GridSize), 'Invalid Size');
            end
        end
    end
end