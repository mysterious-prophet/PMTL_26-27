function runAutoDiff()
    % f(x) = x^2 * sin(x) + cos(x)
    f = @(x) (x .* x) .* sin(x) + cos(x);
    
    % analytical derivative for verification: f'(x) = 2x*sin(x) + x^2*cos(x) - sin(x)
    df_exact = @(x) 2*x.*sin(x) + (x.^2).*cos(x) - sin(x);
    
    x_vals = linspace(-5, 5, 100);
    val_autodiff = zeros(size(x_vals));
    der_autodiff = zeros(size(x_vals));
    
    for i = 1:length(x_vals)
        x_dual = DualNumber(x_vals(i), 1.0);
        % calls overloaded operators automatically
        result = f(x_dual);
        
        val_autodiff(i) = result.Val;
        der_autodiff(i) = result.Der;
    end
    
    figure('Color', 'w');
    hold on;
    grid on;
    plot(x_vals, val_autodiff, 'k-', 'LineWidth', 1.5, 'DisplayName', 'f(x) via DualNumber');
    plot(x_vals, df_exact(x_vals), 'b-', 'LineWidth', 2.5, 'DisplayName', 'Analytical f''(x)');
    plot(x_vals, der_autodiff, 'ro', 'MarkerSize', 5, 'DisplayName', 'AutoDiff f''(x)');
    title('Forward-Mode Automatic Differentiation via OOP Operator Overloading');
    xlabel('x');
    ylabel('Value');
    legend('Location', 'best');
end