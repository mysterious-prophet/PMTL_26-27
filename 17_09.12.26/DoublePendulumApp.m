classdef DoublePendulumApp < handle
    properties
        % figure, axes
        Fig
        Ax
        % pendulums 1, 2
        P1
        P2
        % timer
        SimTimer
        % pendulum params.
        HRod1
        HRod2
        HTrail1
        HTrail2
        SlM1
        SlM2
        SlPerturb
        % trail bool, start button
        ChkTrail
        BtnStart
    end
    
    methods
        function obj = DoublePendulumApp()
            obj.Fig = uifigure('Name', 'Double Pendulum App', ...
                'Position', [100 100 900 550], 'CloseRequestFcn', @(~,~) obj.onClose());
            gl = uigridlayout(obj.Fig, [1, 2]);
            gl.ColumnWidth = {260, '1x'};
            
            % left - controls
            ctrl = uigridlayout(gl, [10, 1]);
            % row height summaries
            ctrl.RowHeight = {20, 45, 20, 45, 20, 45, 30, 35, 35, 35};
            
            uilabel(ctrl, 'Text', 'Mass 1 (kg):');
            obj.SlM1 = uislider(ctrl, 'Limits', [0.5 5], 'Value', 1.0);
            uilabel(ctrl, 'Text', 'Mass 2 (kg):');
            obj.SlM2 = uislider(ctrl, 'Limits', [0.5 5], 'Value', 1.0);
            uilabel(ctrl, 'Text', 'Initial Perturbation (rad):');
            obj.SlPerturb = uislider(ctrl, 'Limits', [0.0001 0.1], 'Value', 0.005);
            
            obj.ChkTrail = uicheckbox(ctrl, 'Text', 'Show Tip Trails', 'Value', true);
            obj.BtnStart = uibutton(ctrl, 'Text', 'Start', 'BackgroundColor', [0.2 0.7 0.3], ...
                'FontColor', 'w', 'ButtonPushedFcn', @(~,~) obj.onToggleRun());
            uibutton(ctrl, 'Text', 'Reset Simulation', 'ButtonPushedFcn', @(~,~) obj.onReset());
            uibutton(ctrl, 'Text', 'Save Snapshot (.png)', 'ButtonPushedFcn', @(~,~) obj.onSavePlot());
            
            % right - axes
            obj.Ax = uiaxes(gl);
            hold(obj.Ax, 'on');
            axis(obj.Ax, 'equal');
            grid(obj.Ax, 'on');
            xlim(obj.Ax, [-2.2 2.2]);
            ylim(obj.Ax, [-2.2 2.2]);
            
            obj.HRod1   = plot(obj.Ax, 0, 0, 'b-o', 'LineWidth', 2, 'MarkerFaceColor', 'b');
            obj.HRod2   = plot(obj.Ax, 0, 0, 'r-o', 'LineWidth', 2, 'MarkerFaceColor', 'r');
            obj.HTrail1 = plot(obj.Ax, nan, nan, 'b-', 'Color', [0 0 1 0.35]);
            obj.HTrail2 = plot(obj.Ax, nan, nan, 'r-', 'Color', [1 0 0 0.35]);
            
            % non-blocking timer, ~33 fps
            obj.SimTimer = timer('ExecutionMode', 'fixedRate', 'Period', 0.03, ...
                'TimerFcn', @(~,~) obj.onTick());
            obj.onReset();
        end

        % stop SimTimer if running, init. obj.P1 and obj.P2
        % using SlM1.Value, SlM2.Value, and SlPerturb.Value, then call obj.refreshPlot()
        function onReset(obj)
            if strcmp(obj.SimTimer.Running, 'on')
                stop(obj.SimTimer);
                obj.BtnStart.Text = 'Start';
            end
            m1 = obj.SlM1.Value;
            m2 = obj.SlM2.Value;
            eps_th = obj.SlPerturb.Value;
            obj.P1 = DoublePendulum([pi/2, pi/2, 0, 0], 1.0, 1.0, m1, m2);
            obj.P2 = DoublePendulum([pi/2, pi/2 + eps_th, 0, 0], 1.0, 1.0, m1, m2);
            obj.refreshPlot();
        end
        
        % if SimTimer.Running is off, start it and set
        % BtnStart.Text = 'Pause', otherwise stop it and set BtnStart.Text = 'Start'
        function onToggleRun(obj)
            if strcmp(obj.SimTimer.Running, 'off')
                start(obj.SimTimer);
                obj.BtnStart.Text = 'Pause';
                obj.BtnStart.BackgroundColor = [0.9 0.8 0];
            else
                stop(obj.SimTimer);
                obj.BtnStart.Text = 'Start';
                obj.BtnStart.BackgroundColor = [0.2 0.7 0.3];
            end
        end
        
        % advance pendulums by stepRK4(0.025) and call obj.refreshPlot()
        function onTick(obj)
            obj.P1.stepRK4(0.025);
            obj.P2.stepRK4(0.025);
            obj.refreshPlot();
        end
        
        % update plot
        function refreshPlot(obj)
            [x1a, y1a, x2a, y2a] = obj.P1.getCartesian();
            [x1b, y1b, x2b, y2b] = obj.P2.getCartesian();
            set(obj.HRod1, 'XData', [0 x1a x2a], 'YData', [0 y1a y2a]);
            set(obj.HRod2, 'XData', [0 x1b x2b], 'YData', [0 y1b y2b]);
            
            if obj.ChkTrail.Value && ~isempty(obj.P1.Trail)
                set(obj.HTrail1, 'XData', obj.P1.Trail(:,1), 'YData', obj.P1.Trail(:,2));
                set(obj.HTrail2, 'XData', obj.P2.Trail(:,1), 'YData', obj.P2.Trail(:,2));
            else
                set(obj.HTrail1, 'XData', nan, 'YData', nan);
                set(obj.HTrail2, 'XData', nan, 'YData', nan);
            end
            % limit rate of updades to 20 per second
            drawnow limitrate;
        end
        
        % save .png image of the axes
        function onSavePlot(obj)
            [file, path] = uiputfile('pendulum_plot.png', 'Save Plot');
            % short form if
            if isequal(file, 0), return; end
            exportgraphics(obj.Ax, fullfile(path, file), 'Resolution', 300);
        end

        % stop and delete obj.SimTimer before deleting obj.Fig
        function onClose(obj)
            if ~isempty(obj.SimTimer) && isvalid(obj.SimTimer)
                stop(obj.SimTimer);
                delete(obj.SimTimer);
            end
            delete(obj.Fig);
        end
    end
end