classdef MarkovTextApp < handle
    properties
        Fig
        Model
        % edits with seed words
        EditW1
        EditW2
        % text length spinner
        SpinLen
        % output text area, status label
        TxtOutput
        LblStatus
    end
    
    methods
        function obj = MarkovTextApp()
            obj.Model = MarkovTextModel();
            
            obj.Fig = uifigure('Name', 'Markov Chain Text App', 'Position', [150 150 750 450]);
            gl = uigridlayout(obj.Fig, [1, 2]);
            gl.ColumnWidth = {240, '1x'};
            
            % left - controls
            left = uigridlayout(gl, [8, 1]);
            left.RowHeight = {35, 25, 22, 30, 22, 30, 35, 35};
            
            uibutton(left, 'Text', 'Load Corpus', 'ButtonPushedFcn', @(~,~) obj.onLoadCorpus());
            obj.LblStatus = uilabel(left, 'Text', 'No corpus loaded', 'FontColor', [0.5 0.5 0.5]);
            
            uilabel(left, 'Text', 'Seed Words (Word 1 / Word 2):');
            seedRow = uigridlayout(left, [1, 2], 'Padding', [0 0 0 0]);
            obj.EditW1 = uieditfield(seedRow, 'text', 'Value', 'the');
            obj.EditW2 = uieditfield(seedRow, 'text', 'Value', 'matrix');
            
            uilabel(left, 'Text', 'Words to Generate:');
            obj.SpinLen = uispinner(left, 'Limits', [5 200], 'Value', 30);
            
            uibutton(left, 'Text', 'Generate Text', 'BackgroundColor', [0.2 0.5 0.9], ...
                'FontColor', 'w', 'ButtonPushedFcn', @(~,~) obj.onGenerate());
            uibutton(left, 'Text', 'Export Output (.txt)...', 'ButtonPushedFcn', @(~,~) obj.onExport());
            
            % right - text area
            obj.TxtOutput = uitextarea(gl, 'Editable', 'off', 'FontSize', 14, ...
                'Value', {'Load a .txt file to train the Markov model.'});
        end

        % call [file, path] = uigetfile('*.txt').
        % handle cancel (if isequal(file, 0), return; end). re-inst. obj.Model,
        % call trainFromFile(fullfile(path, file)), and update obj.LblStatus.Text
        function onLoadCorpus(obj)
            [file, path] = uigetfile('*.txt', 'Select Training Corpus');
            if isequal(file, 0), return; end
            
            obj.Model = MarkovTextModel();
            obj.Model.trainFromFile(fullfile(path, file));
            obj.LblStatus.Text = sprintf('Loaded: %d states', obj.Model.Transitions.Count);
            obj.LblStatus.FontColor = [0.1 0.6 0.1];
        end
        
        % if obj.Model.Transitions.Count == 0, show uialert().
        % otherwise call obj.Model.generateText() using EditW1, EditW2, SpinLen
        % and display the result in obj.TxtOutput.Value
        function onGenerate(obj)
            if obj.Model.Transitions.Count == 0
                uialert(obj.Fig, 'Please load a .txt corpus first.', 'Model Not Trained');
                return;
            end
            w1 = string(strtrim(obj.EditW1.Value));
            w2 = string(strtrim(obj.EditW2.Value));
            out = obj.Model.generateText(w1, w2, obj.SpinLen.Value);
            obj.TxtOutput.Value = {char(out)};
        end
        
        % use uiputfile('*.txt') to save obj.TxtOutput.Value via writelines()
        function onExport(obj)
            [file, path] = uiputfile('generated_text.txt', 'Save Generated Text');
            if isequal(file, 0), return; end
            writelines(string(obj.TxtOutput.Value), fullfile(path, file));
        end
    end
end