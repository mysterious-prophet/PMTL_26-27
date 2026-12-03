classdef MarkovTextModel < handle
    properties
        % containers.Map mapping "word1 word2" -> string array of next possible words
        Transitions
    end
    
    methods
        function obj = MarkovTextModel()
            obj.Transitions = containers.Map('KeyType', 'char', 'ValueType', 'any');
        end
        
        function trainFromFile(obj, filename)
            raw_text = strjoin(readlines(filename), " ");
            words = split(lower(strtrim(raw_text)));
            words(words == "") = [];
            
            % get possible transitions
            for i = 1:(length(words) - 2)
                key = char(words(i) + " " + words(i+1));
                next_word = words(i+2);
                
                if isKey(obj.Transitions, key)
                    current_list = obj.Transitions(key);
                    obj.Transitions(key) = [current_list, next_word];
                else
                    obj.Transitions(key) = next_word;
                end
            end
            fprintf('Trained Markov model on %d words (%d unique states).\n', ...
                length(words), obj.Transitions.Count);
        end
        
        function sentence = generateText(obj, start_w1, start_w2, num_words)
            w1 = lower(start_w1);
            w2 = lower(start_w2);
            output_words = [w1, w2];
            
            % generate random sentence
            for i = 1:num_words
                key = char(w1 + " " + w2);
                if isKey(obj.Transitions, key)
                    candidates = obj.Transitions(key);
                    pick_idx = randi(length(candidates));
                    next_w = candidates(pick_idx);
                    
                    output_words = [output_words, next_w];
                    w1 = w2;
                    w2 = next_w;
                else
                    break;
                end
            end
            sentence = strjoin(output_words, " ");
        end
    end
end