classdef DoublePendulum < handle
    properties
        % angles, angular velocities [theta1, theta2, omega1, omega2]
        State
        % length of rods, masses of balls
        L1; L2; M1; M2;
        G = 9.81;
        % matrix of history
        Trail = []
    end
    
    methods
        function obj = DoublePendulum(init_state, L1, L2, M1, M2)
            obj.State = init_state;
            obj.L1 = L1; obj.L2 = L2; obj.M1 = M1; obj.M2 = M2;
        end
        
        % get cartesian coords
        function [x1, y1, x2, y2] = getCartesian(obj)
            th1 = obj.State(1);
            th2 = obj.State(2);
            x1 = obj.L1 * sin(th1);
            y1 = -obj.L1 * cos(th1);
            x2 = x1 + obj.L2 * sin(th2);
            y2 = y1 - obj.L2 * cos(th2);
        end
        
        % 4th order Runge Kutta
        function stepRK4(obj, dt)
            s = obj.State;
            k1 = obj.derivatives(s);
            k2 = obj.derivatives(s + 0.5 * dt * k1);
            k3 = obj.derivatives(s + 0.5 * dt * k2);
            k4 = obj.derivatives(s + dt * k3);
            
            obj.State = s + (dt / 6) * (k1 + 2*k2 + 2*k3 + k4);
            
            [~, ~, x2, y2] = obj.getCartesian();
            obj.Trail = [obj.Trail; x2, y2];
        end
        
        % Lagrangian equations of motion
        function ds = derivatives(obj, s)
            th1 = s(1); th2 = s(2); w1 = s(3); w2 = s(4);
            dth = th2 - th1;
            
            den1 = (obj.M1 + obj.M2) * obj.L1 - obj.M2 * obj.L1 * cos(dth)^2;
            den2 = (obj.L2 / obj.L1) * den1;
            
            dw1 = (obj.M2 * obj.L1 * w1^2 * sin(dth) * cos(dth) + ...
                   obj.M2 * obj.G * sin(th2) * cos(dth) + ...
                   obj.M2 * obj.L2 * w2^2 * sin(dth) - ...
                   (obj.M1 + obj.M2) * obj.G * sin(th1)) / den1;
                   
            dw2 = (-obj.M2 * obj.L2 * w2^2 * sin(dth) * cos(dth) + ...
                   (obj.M1 + obj.M2) * (obj.G * sin(th1) * cos(dth) - ...
                   obj.L1 * w1^2 * sin(dth) - obj.G * sin(th2))) / den2;
                   
            ds = [w1, w2, dw1, dw2];
        end
    end
end