classdef ValueHeatGrid
    % value class, copy-on-write semantics
    properties
        Temperature
        Alpha
    end
    methods
        function obj = ValueHeatGrid(init_temp, alpha)
            obj.Temperature = init_temp;
            obj.Alpha = alpha;
        end
        
        % must return obj
        function obj = diffuseStep(obj)
            T = obj.Temperature;
            laplacian = T(1:end-2) - 2*T(2:end-1) + T(3:end);
            obj.Temperature(2:end-1) = T(2:end-1) + obj.Alpha * laplacian;
        end
    end
end