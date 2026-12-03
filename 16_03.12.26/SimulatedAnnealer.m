classdef SimulatedAnnealer < handle
    properties
        ObjectiveFcn
        CurrentPos
        CurrentCost
        BestPos
        BestCost
        Temperature
        CoolingRate
        History
    end
    
    methods
        function obj = SimulatedAnnealer(func, start_pos, T0, alpha)
            obj.ObjectiveFcn = func;
            obj.CurrentPos = start_pos;
            obj.CurrentCost = func(start_pos(1), start_pos(2));
            obj.BestPos = start_pos;
            obj.BestCost = obj.CurrentCost;
            obj.Temperature = T0;
            obj.CoolingRate = alpha;
            obj.History = start_pos;
        end
        
        function step(obj)
            % select candidate position
            candidate_pos = obj.CurrentPos + randn(1, 2) * 0.4;
            candidate_pos = max(-5, min(5, candidate_pos));
            candidate_cost = obj.ObjectiveFcn(candidate_pos(1), candidate_pos(2));
            
            % if candidate better or based on temp. -> accept candidate
            delta_E = candidate_cost - obj.CurrentCost;
            if delta_E < 0 || rand() < exp(-delta_E / obj.Temperature)
                obj.CurrentPos = candidate_pos;
                obj.CurrentCost = candidate_cost;
                
                if obj.CurrentCost < obj.BestCost
                    obj.BestCost = obj.CurrentCost;
                    obj.BestPos = obj.CurrentPos;
                end
            end

            % cool system temperature
            obj.Temperature = obj.Temperature * obj.CoolingRate;
            obj.History = [obj.History; obj.CurrentPos];
        end
    end
end