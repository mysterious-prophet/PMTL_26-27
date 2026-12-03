classdef EpidemicModel < handle
    properties
        N
        BoxSize
        % positions, velocitions
        Pos
        Vel
        % states: 0 = susceptible, 1 = infected, 2 = recovered, 3 = deceased
        State
        % days since infection
        DaysInfected
        % disease infection radius and probability
        InfectRadius = 4.0
        InfectProb = 0.3
        % days to recover from infection
        RecoveryDays = 14
        % fatality rate
        MortalityRate = 0.08
        % n % of survivors gain immunity; m % return to susceptible
        ImmunityRate = 0.20
        % [S_count, I_count, R_count, D_count] per step
        History = []
    end
    
    methods
        function obj = EpidemicModel(num_agents, init_infected, box_size)
            obj.N = num_agents;
            obj.BoxSize = box_size;

            % init random positions and velocities
            obj.Pos = rand(num_agents, 2) * box_size;
            angles = rand(num_agents, 1) * 2 * pi;
            obj.Vel = [cos(angles), sin(angles)] * 1.2;
            
            obj.State = zeros(num_agents, 1);
            obj.State(1:init_infected) = 1;
            obj.DaysInfected = zeros(num_agents, 1);
        end
        
        % update state of the model
        function step(obj)
            % move living agents, reflect off walls
            alive = (obj.State ~= 3);
            obj.Pos(alive, :) = obj.Pos(alive, :) + obj.Vel(alive, :);
            
            hit_low  = obj.Pos < 0;
            hit_high = obj.Pos > obj.BoxSize;
            obj.Vel(hit_low | hit_high) = -obj.Vel(hit_low | hit_high);
            obj.Pos = max(0, min(obj.BoxSize, obj.Pos));
            
            % stochastic movement
            s_idx = find(obj.State == 0);
            i_idx = find(obj.State == 1);
            
            % exposition to disease and transmission
            if ~isempty(s_idx) && ~isempty(i_idx)
                dx = obj.Pos(s_idx, 1) - obj.Pos(i_idx, 1)';
                dy = obj.Pos(s_idx, 2) - obj.Pos(i_idx, 2)';
                dist = sqrt(dx.^2 + dy.^2);
                
                exposed = any(dist < obj.InfectRadius, 2);
                newly_infected = s_idx(exposed & (rand(length(s_idx), 1) < obj.InfectProb));
                obj.State(newly_infected) = 1;
            end
            
            % recovery, immunity, mortality resolution
            inf_mask = (obj.State == 1);
            obj.DaysInfected(inf_mask) = obj.DaysInfected(inf_mask) + 1;
            
            resolving = find(inf_mask & (obj.DaysInfected >= obj.RecoveryDays));
            if ~isempty(resolving)
                dies = rand(length(resolving), 1) < obj.MortalityRate;
                
                dead_idx = resolving(dies);
                surv_idx = resolving(~dies);
                
                obj.State(dead_idx) = 3;
                obj.Vel(dead_idx, :) = 0;
                
                % check which survivors gain immunity, return to susceptible
                immune = rand(length(surv_idx), 1) < obj.ImmunityRate;
                obj.State(surv_idx(immune)) = 2;
                
                no_imm_idx = surv_idx(~immune);
                obj.State(no_imm_idx) = 0;
                obj.DaysInfected(no_imm_idx) = 0;
            end
            
            % log S, I, R, D counts
            obj.History(end+1, :) = [sum(obj.State == 0), sum(obj.State == 1), ...
                                     sum(obj.State == 2), sum(obj.State == 3)];
        end
    end
end