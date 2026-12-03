classdef DualNumber
    properties
        % f(x) and f'(x)
        Val
        Der
    end
    
    methods
        % constructor
        function obj = DualNumber(v, d)
            obj.Val = v;
            obj.Der = d;
        end
        
        % overload +
        function r = plus(a, b)
            r = DualNumber(a.Val + b.Val, a.Der + b.Der);
        end
        
        % overload element-wise multiplication .*
        function r = times(a, b)
            new_val = a.Val * b.Val;
            new_der = a.Der * b.Val + a.Val * b.Der;
            r = DualNumber(new_val, new_der);
        end
        
        % overload sin() and cos()
        function r = sin(a)
            r = DualNumber(sin(a.Val), cos(a.Val) * a.Der);
        end
        
        function r = cos(a)
            r = DualNumber(cos(a.Val), -sin(a.Val) * a.Der);
        end
    end
end