classdef GeneticOptimizer < handle
    properties
        FitnessFcn
        PopSize
        Bounds
        MutationRate
        Population
        BestCost = Inf
        BestGenome
    end
    
    methods
        function obj = GeneticOptimizer(func, pop_size, bounds, mut_rate)
            obj.FitnessFcn = func;
            obj.PopSize = pop_size;
            obj.Bounds = bounds;
            obj.MutationRate = mut_rate;
            % init random population within bounds
            span = bounds(2) - bounds(1);
            obj.Population = bounds(1) + span * rand(pop_size, 2);
        end
        
        function evolveGeneration(obj)
            % evaluation, sorting
            costs = obj.FitnessFcn(obj.Population(:,1), obj.Population(:,2));
            [sorted_costs, idx] = sort(costs, 'ascend');
            obj.Population = obj.Population(idx, :);
            
            if sorted_costs(1) < obj.BestCost
                obj.BestCost = sorted_costs(1);
                obj.BestGenome = obj.Population(1, :);
            end
            
            % selection (top 50 % survive)
            half = obj.PopSize / 2;
            parents = obj.Population(1:half, :);
            
            % crossover, mutation
            children = zeros(half, 2);
            for i = 1:half
                p_idx = randperm(half, 2);
                child = 0.5 * (parents(p_idx(1), :) + parents(p_idx(2), :));
                
                if rand() < obj.MutationRate
                    child = child + randn(1, 2) * 30;
                end
                children(i, :) = child;
            end
            
            % next generation replacement
            obj.Population = max(obj.Bounds(1), min(obj.Bounds(2), [parents; children]));
        end
    end
end