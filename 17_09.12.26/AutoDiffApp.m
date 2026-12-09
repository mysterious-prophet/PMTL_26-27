classdef AutoDiffApp < handle
    properties
        % figure, axes, slider, label, point and tangent
        Fig
        Ax
        SliderX
        LblInfo
        HPoint
        HTangent
        Func = @(x) (x .* x) .* sin(x) + cos(x)
    end
    
    methods
        function obj = AutoDiffApp()
            % ui figure and position
            obj.Fig = uifigure('Name', 'AutoDiff Tangent App', 'Position', [100 100 800 500]);
            % grid layout 2x1 inside the figure
            gl = uigridlayout(obj.Fig, [2, 1]);
            % first row variable, second row 90 px
            gl.RowHeight = {'1x', 90};
            
            % top - plot canvas
            obj.Ax = uiaxes(gl);
            hold(obj.Ax, 'on'); 
            grid(obj.Ax, 'on');
            x_grid = linspace(-5, 5, 300);
            plot(obj.Ax, x_grid, obj.Func(x_grid), 'k-', 'LineWidth', 2, 'DisplayName', 'f(x)');
            obj.HTangent = plot(obj.Ax, nan, nan, 'r--', 'LineWidth', 2, 'DisplayName', 'Tangent Line');
            obj.HPoint   = plot(obj.Ax, nan, nan, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b', 'DisplayName', 'x_0');
            ylim(obj.Ax, [-30 30]);
            legend(obj.Ax, 'Location', 'northwest');
            title(obj.Ax, 'Exact Tangent Line via DualNumber Automatic Differentiation');
            
            % bottom - control bar
            ctrl = uigridlayout(gl, [1, 2]);
            ctrl.ColumnWidth = {'1x', 260};
            
            obj.SliderX = uislider(ctrl, 'Limits', [-5 5], 'Value', 1.0, ...
                'ValueChangingFcn', @(src, evt) obj.updateTangent(evt.Value));
            obj.LblInfo = uilabel(ctrl, 'Text', '', 'FontSize', 13, 'FontWeight', 'bold');
            
            obj.updateTangent(1.0);
        end
        
        function updateTangent(obj, x0)
            % init dual number and pass it to obj.Func
            res = obj.Func(DualNumber(x0, 1.0));
            y0 = res.Val;
            slope = res.Der;
            
            % compute local tangent line
            x_tan = [x0 - 1.5, x0 + 1.5];
            y_tan = y0 + slope * (x_tan - x0);
            
            % update XData, YData
            % could be done with =, but set allows multiple assignment
            set(obj.HPoint, 'XData', x0, 'YData', y0);
            set(obj.HTangent, 'XData', x_tan, 'YData', y_tan);
            % dynamically set label text
            obj.LblInfo.Text = sprintf('x0 = %.2f | f(x0) = %.2f | f''(x0) = %.2f', x0, y0, slope);
        end
    end
end