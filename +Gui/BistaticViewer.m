classdef BistaticViewer < handle
    methods (Static)
        function figOut = show(txPos, rxPos, targetList, is3D, figIn)
            if nargin < 4 || isempty(is3D)
                is3D = false;
            end
            
            if nargin < 5 || isempty(figIn)
                figOut = figure('Name', 'Geometria Bistatyczna');
            else
                figOut = figIn;
                figure(figOut);
                clf(figOut);
            end
            
            ax = axes(figOut);
            hold(ax, 'on');
            
            txPos = txPos(:);
            rxPos = rxPos(:);
            midPoint = (txPos + rxPos) / 2;
            Rb_3D = norm(rxPos - txPos);
            
            if is3D
                plot3(ax, [txPos(1), rxPos(1)], [txPos(2), rxPos(2)], [txPos(3), rxPos(3)], 'k--', 'LineWidth', 2.5, 'HandleVisibility', 'off');
                text(ax, midPoint(1), midPoint(2), midPoint(3), sprintf('  R_b = %.1f m', Rb_3D), 'VerticalAlignment', 'bottom', 'FontWeight', 'bold');
                
                plot3(ax, txPos(1), txPos(2), txPos(3), 'v', 'MarkerSize', 10, 'MarkerFaceColor', 'b', 'DisplayName', 'Nadajnik (Tx)');
                plot3(ax, rxPos(1), rxPos(2), rxPos(3), '^', 'MarkerSize', 10, 'MarkerFaceColor', 'r', 'DisplayName', 'Odbiornik (Rx)');
                
                v1 = (rxPos - txPos) / max(Rb_3D, eps);
                tmp = [0; 0; 1];
                if abs(dot(v1, tmp)) > 0.99
                    tmp = [1; 0; 0];
                end
                v2 = cross(v1, tmp); 
                v2 = v2 / norm(v2);
                v3 = cross(v1, v2);
                R_mat = [v1, v2, v3];
                
                colors = lines(length(targetList));
                
                for i = 1:length(targetList)
                    tgtPos = targetList{i}.position(:);
                    R1 = norm(txPos - tgtPos);
                    R2 = norm(rxPos - tgtPos);
                    
                    a = (R1 + R2) / 2;
                    c = Rb_3D / 2;
                    b = sqrt(max(a^2 - c^2, 0));
                    
                    [X, Y, Z] = ellipsoid(0, 0, 0, a, b, b, 30);
                    pts = [X(:) Y(:) Z(:)] * R_mat';
                    X(:) = pts(:,1) + midPoint(1);
                    Y(:) = pts(:,2) + midPoint(2);
                    Z(:) = pts(:,3) + midPoint(3);
                    
                    surf(ax, X, Y, Z, 'FaceColor', colors(i,:), 'FaceAlpha', 0.15, 'EdgeColor', 'none', 'HandleVisibility', 'off');
                    
                    targetName = regexprep(class(targetList{i}), 'Entities\.Targets\.', '');
                    plot3(ax, tgtPos(1), tgtPos(2), tgtPos(3), 'o', 'MarkerSize', 8, 'MarkerFaceColor', colors(i,:), 'DisplayName', targetName);
                end
                
                xlabel(ax, 'Wspolrzedna X [m]');
                ylabel(ax, 'Wspolrzedna Y [m]');
                zlabel(ax, 'Wspolrzedna Z [m]');
                view(ax, 3);
            else
                tx2D = txPos(1:2);
                rx2D = rxPos(1:2);
                Rb_2D = norm(tx2D - rx2D);
                mid2D = (tx2D + rx2D) / 2;
                
                plot(ax, [tx2D(1), rx2D(1)], [tx2D(2), rx2D(2)], 'k--', 'LineWidth', 2.5, 'HandleVisibility', 'off');
                text(ax, mid2D(1), mid2D(2), sprintf('  R_b = %.1f m', Rb_3D), 'VerticalAlignment', 'bottom', 'FontWeight', 'bold','FontSize',14);
                
                plot(ax, tx2D(1), tx2D(2), 'v', 'MarkerSize', 10, 'MarkerFaceColor', 'b', 'DisplayName', 'Nadajnik (Tx)');
                plot(ax, rx2D(1), rx2D(2), '^', 'MarkerSize', 10, 'MarkerFaceColor', 'r', 'DisplayName', 'Odbiornik (Rx)');
                
                theta = linspace(0, 2*pi, 150);
                alpha = atan2(rx2D(2) - tx2D(2), rx2D(1) - tx2D(1));
                colors = lines(length(targetList));
                
                for i = 1:length(targetList)
                    tgtPos = targetList{i}.position(:);
                    tgt2D = tgtPos(1:2);
                    
                    R1_3D = norm(txPos - tgtPos);
                    R2_3D = norm(rxPos - tgtPos);
                    
                    R1_2D = norm(tx2D - tgt2D);
                    R2_2D = norm(rx2D - tgt2D);
                    
                    a = (R1_2D + R2_2D) / 2;
                    c = Rb_2D / 2;
                    b = sqrt(max(a^2 - c^2, 0));
                    
                    x_ell = a * cos(theta) * cos(alpha) - b * sin(theta) * sin(alpha) + mid2D(1);
                    y_ell = a * cos(theta) * sin(alpha) + b * sin(theta) * cos(alpha) + mid2D(2);
                    
                    plot(ax, x_ell, y_ell, '-', 'Color', [colors(i,:) 0.5], 'LineWidth', 2.5, 'HandleVisibility', 'off');
                    
                    targetName = regexprep(class(targetList{i}), 'Entities\.Targets\.', '');
                    plot(ax, tgt2D(1), tgt2D(2), 'o', 'MarkerSize', 8, 'MarkerFaceColor', colors(i,:), 'DisplayName', targetName);
                    
                    x_lbl = a * cos(pi/2) * cos(alpha) - b * sin(pi/2) * sin(alpha) + mid2D(1) + 1600;
                    y_lbl = a * cos(pi/2) * sin(alpha) + b * sin(pi/2) * cos(alpha) + mid2D(2) - 150;
                    text(ax, x_lbl, y_lbl, sprintf('  R_{bi%d} = %.1f m', i, R1_3D + R2_3D - Rb_3D), 'Color', colors(i,:), 'FontSize', 14, 'FontWeight', 'bold');
                end
                
                xlabel(ax, 'Współrzędna X [m]','FontSize',14);
                ylabel(ax, 'Współrzędna Y [m]','FontSize',14);
                view(ax, 2);
            end
            
            grid(ax, 'on');
            axis(ax, 'equal');
            legend(ax, 'Location', 'best');
        end
    end
end