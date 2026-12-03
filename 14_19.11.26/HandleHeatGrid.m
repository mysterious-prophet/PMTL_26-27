classdef HandleHeatGrid < handle
    % handle class - reference semantics (in-place change)
    properties
        Temperature
        Alpha
    end
    methods
        function obj = HandleHeatGrid(init_temp, alpha)
            obj.Temperature = init_temp;
            obj.Alpha = alpha;
        end
        
        % modifies state in-place, no output argument needed
        function diffuseStep(obj)
            T = obj.Temperature;
            laplacian = T(1:end-2) - 2*T(2:end-1) + T(3:end);
            obj.Temperature(2:end-1) = T(2:end-1) + obj.Alpha * laplacian;
        end
    end
end