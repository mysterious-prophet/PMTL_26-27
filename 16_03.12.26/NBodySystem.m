classdef NBodySystem < handle
    properties
        % positions, velocities, accelerations, masses
        Pos
        Vel
        Acc
        Mass
        G = 9.81;
        Softening = 1e-4
        EnergyHistory = []
    end
    
    methods
        function obj = NBodySystem(pos, vel, mass, G)
            obj.Pos = pos;
            obj.Vel = vel;
            obj.Mass = mass(:);
            obj.G = G;
            obj.Acc = obj.computeAccelerations();
        end
        
        % compute bodies accelarations
        function a = computeAccelerations(obj)
            N = length(obj.Mass);
            dx = obj.Pos(:,1)' - obj.Pos(:,1);
            dy = obj.Pos(:,2)' - obj.Pos(:,2);
            
            inv_r3 = (dx.^2 + dy.^2 + obj.Softening^2).^(-1.5);
            inv_r3(1:N+1:end) = 0;
            
            ax = obj.G * (dx .* inv_r3) * obj.Mass;
            ay = obj.G * (dy .* inv_r3) * obj.Mass;
            a = [ax, ay];
        end
        
        % Verlet integration step
        function stepVerlet(obj, dt)
            obj.Pos = obj.Pos + obj.Vel * dt + 0.5 * obj.Acc * dt^2;
            acc_new = obj.computeAccelerations();
            obj.Vel = obj.Vel + 0.5 * (obj.Acc + acc_new) * dt;
            obj.Acc = acc_new;
            
            obj.EnergyHistory(end+1) = obj.computeTotalEnergy();
        end
        
        % total system energy
        function E = computeTotalEnergy(obj)
            N = length(obj.Mass);
            K = 0.5 * sum(obj.Mass .* sum(obj.Vel.^2, 2));
            
            dx = obj.Pos(:,1)' - obj.Pos(:,1);
            dy = obj.Pos(:,2)' - obj.Pos(:,2);
            r = sqrt(dx.^2 + dy.^2 + obj.Softening^2);
            
            mass_prod = obj.Mass * obj.Mass';
            pot_matrix = -obj.G * mass_prod ./ r;
            pot_matrix(1:N+1:end) = 0;
            U = 0.5 * sum(pot_matrix(:));
            
            E = K + U;
        end
    end
end