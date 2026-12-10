classdef CalculatorApp < handle
    properties
        Fig
        % history line label
        LblExpr
        % main display
        Display
        CurrentInput = '0'
        StoredValue = []
        PendingOp = ''
        ResetOnNextDigit = true
        HasError = false
    end
    
    methods
        function obj = CalculatorApp()
            % create figure and turn off resize
            obj.Fig = uifigure('Name', 'Calculator', 'Position', [250 200 320 460], 'Resize', 'off');
            % 3x1 grid
            gl = uigridlayout(obj.Fig, [3, 1]);
            % row heights, 28px, 55px, variable
            gl.RowHeight = {28, 55, '1x'};
            gl.RowSpacing = 4;
            
            % history label
            obj.LblExpr = uilabel(gl, 'Text', '', 'HorizontalAlignment', 'right', ...
                'FontSize', 13, 'FontColor', [0.45 0.45 0.45]);
            
            % main display not directly editable
            obj.Display = uieditfield(gl, 'text', 'Value', '0', 'Editable', 'off', ...
                'HorizontalAlignment', 'right', 'FontSize', 28, 'FontWeight', 'bold');
            
            % 5x4 keypad
            pad = uigridlayout(gl, [5, 4]);
            pad.RowSpacing = 5;
            pad.ColumnSpacing = 5;
           
            layout = { ...
                'CE', 'C', '<-', '/'; ...
                '7', '8', '9', '*'; ...
                '4', '5', '6', '-'; ...
                '1', '2', '3', '+'; ...
                '+/-', '0', '.', '=' };
                
            for r = 1:5
                for c = 1:4
                    label = layout{r, c};
                    btn = uibutton(pad, 'Text', label, 'FontSize', 16, 'FontWeight', 'bold', ...
                        'ButtonPushedFcn', @(~,~) obj.onKeyPress(label));
                    
                    % highlight "=" and operator buttons, change background
                    % color
                    if strcmp(label, '=')
                        btn.BackgroundColor = [0.15 0.45 0.85];
                        btn.FontColor = 'w';
                    elseif ismember(label, {'/', '*', '-', '+', 'CE', 'C', '<-'})
                        btn.BackgroundColor = [0.90 0.90 0.90];
                    else
                        btn.BackgroundColor = [0.98 0.98 0.98];
                    end
                end
            end
        end
        
        function updateDisplay(obj)
            obj.Display.Value = obj.CurrentInput;
        end

        % handle and route button presses
        function onKeyPress(obj, key)
            if ismember(key, {'0','1','2','3','4','5','6','7','8','9'})
                obj.handleDigit(key);
            elseif strcmp(key, '.')
                obj.handleDecimal();
            elseif ismember(key, {'+', '-', '*', '/'})
                obj.handleOperator(key);
            elseif strcmp(key, '=')
                obj.handleEquals();
            % clear all, including history
            elseif strcmp(key, 'C')
                obj.clearAll();
            % clear current expression
            elseif strcmp(key, 'CE')
                if obj.HasError
                    obj.clearAll();
                else
                    obj.CurrentInput = '0';
                    obj.ResetOnNextDigit = true;
                end
            % clear last button press
            elseif strcmp(key, '<-')
                if ~obj.ResetOnNextDigit && ~obj.HasError
                    if length(obj.CurrentInput) > 1
                        obj.CurrentInput(end) = [];
                        if strcmp(obj.CurrentInput, '-')
                            obj.CurrentInput = '0';
                        end
                    else
                        obj.CurrentInput = '0';
                    end
                end
            elseif strcmp(key, '+/-')
                if ~obj.HasError && ~strcmp(obj.CurrentInput, '0')
                    val = -str2double(obj.CurrentInput);
                    obj.CurrentInput = sprintf('%.12g', val);
                end
            end
            obj.updateDisplay();
        end
        
        % handle input digits
        function handleDigit(obj, d)
            % if there's error, clear all
            if obj.HasError, obj.clearAll(); end

            % if first digit in new expression
            if obj.ResetOnNextDigit || strcmp(obj.CurrentInput, '0')
                obj.CurrentInput = d;
                obj.ResetOnNextDigit = false;
            else
                obj.CurrentInput = [obj.CurrentInput, d];
            end
        end
        
        % handle decimal ".", prevent duplicates
        function handleDecimal(obj)
            if obj.HasError, obj.clearAll(); end
            if obj.ResetOnNextDigit
                obj.CurrentInput = '0.';
                obj.ResetOnNextDigit = false;
            elseif ~contains(obj.CurrentInput, '.')
                obj.CurrentInput = [obj.CurrentInput, '.'];
            end
        end
        
        function handleOperator(obj, op)
            if obj.HasError, return; end

            val = str2double(obj.CurrentInput);
            
            % if there is an pending operation and digits to be processed
            if ~isempty(obj.PendingOp) && ~obj.ResetOnNextDigit
                res = obj.evaluateOp(obj.StoredValue, val, obj.PendingOp);
                if isnan(res) || isinf(res)
                    obj.triggerError();
                    return;
                end
                obj.StoredValue = res;
                obj.CurrentInput = sprintf('%.12g', res);
            else
                obj.StoredValue = val;
            end
            
            % change memory label and assign pending op.
            obj.PendingOp = op;
            obj.ResetOnNextDigit = true;
            obj.LblExpr.Text = sprintf('%.12g %s', obj.StoredValue, obj.PendingOp);
        end
        
        function handleEquals(obj)
            if obj.HasError || isempty(obj.PendingOp), return; end

            val = str2double(obj.CurrentInput);
            res = obj.evaluateOp(obj.StoredValue, val, obj.PendingOp);
            
            if isnan(res) || isinf(res)
                obj.triggerError();
                return;
            end
            
            obj.LblExpr.Text = sprintf('%.12g %s %.12g =', obj.StoredValue, obj.PendingOp, val);
            obj.CurrentInput = sprintf('%.12g', res);
            obj.StoredValue = [];
            obj.PendingOp = '';
            obj.ResetOnNextDigit = true;
        end
        
        function clearAll(obj)
            obj.CurrentInput = '0';
            obj.StoredValue = [];
            obj.PendingOp = '';
            obj.ResetOnNextDigit = true;
            obj.HasError = false;
            obj.LblExpr.Text = '';
        end
        
        function triggerError(obj)
            % with this simple calculator, this is probably the only
            % possible error
            obj.CurrentInput = 'Cannot divide by zero';
            obj.StoredValue = [];
            obj.PendingOp = '';
            obj.HasError = true;
            obj.ResetOnNextDigit = true;
        end
    end
    
    methods (Static)
        % static method does not need an instance of the class,
        % doesn't take obj as input, does not change any
        % properties of the instance
        function res = evaluateOp(a, b, op)
            switch op
                case '+', res = a + b;
                case '-', res = a - b;
                case '*', res = a * b;
                case '/', res = a / b;
            end
        end
    end
end