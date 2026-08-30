classdef Visualizer < handle
    methods (Static)        
        function fig = plotTime(signals, fs, plotMode, fig)
            if nargin < 4; fig = []; end
            if nargin < 3 || isempty(plotMode); plotMode = 'overlay'; end
            signals = Gui.Visualizer.formatSignals(signals);
            [N, M] = size(signals);
            t = (0:N-1).' / fs;
            
            [fig, axList] = Gui.Visualizer.prepareFigure(fig, M, plotMode);
            
            for i = 1:M
                plot(axList(i), t, abs(signals(:, i)));
                xlabel(axList(i), 'Czas [s]');
                ylabel(axList(i), 'Amplituda');
                grid(axList(i), 'on');
            end
            Gui.Visualizer.addLegendOverlay(axList, M, plotMode);
        end
        
        function fig = plotSpectrum(signals, fs, fc, plotMode, fig)
            if nargin < 6; fig = []; end
            if nargin < 5 || isempty(plotMode); plotMode = 'overlay'; end
            if nargin < 3 || isempty(fc); fc = 0; end
            signals = Gui.Visualizer.formatSignals(signals);
            
            [N, M] = size(signals);
            f = (linspace(-fs/2, fs/2, N) + fc)/ 1e6;
            
            [fig, axList] = Gui.Visualizer.prepareFigure(fig, M, plotMode);
            
            for i = 1:M
                X = fftshift(fft(signals(:, i)));
                plot(axList(i), f, 20*log10(abs(X) + eps));
                xlabel(axList(i), 'Częstotliwość [MHz]');
                ylabel(axList(i), 'Amplituda [dB]');
                grid(axList(i), 'on');
            end
            Gui.Visualizer.addLegendOverlay(axList, M, plotMode);
        end
        
        function fig = plotXcorr(signals, fs, plotMode, fig)
            if nargin < 5; fig = []; end
            if nargin < 4 || isempty(plotMode); plotMode = 'overlay'; end
            signals = Gui.Visualizer.formatSignals(signals);
            
            M = size(signals, 2);
            [fig, axList] = Gui.Visualizer.prepareFigure(fig, M, plotMode);
            
            for i = 1:M
                [R, lags] = xcorr(signals(:, i), 'normalized');
                tLags = lags / fs;
                plot(axList(i), tLags, abs(R));
                xlabel(axList(i), 'Opoznienie [s]');
                ylabel(axList(i), 'Modul autokorelacji');
                grid(axList(i), 'on');
            end
            Gui.Visualizer.addLegendOverlay(axList, M, plotMode);
        end
        
        function fig = plotPhase(signals, fs, plotMode, fig)
            if nargin < 5; fig = []; end
            if nargin < 4 || isempty(plotMode); plotMode = 'overlay'; end
            signals = Gui.Visualizer.formatSignals(signals);
            
            [N, M] = size(signals);
            t = (0:N-1).' / fs;
            
            [fig, axList] = Gui.Visualizer.prepareFigure(fig, M, plotMode);
            
            for i = 1:M
                plot(axList(i), t, unwrap(angle(signals(:, i))));
                xlabel(axList(i), 'Czas [s]');
                ylabel(axList(i), 'Faza [rad]');
                grid(axList(i), 'on');
            end
            Gui.Visualizer.addLegendOverlay(axList, M, plotMode);
        end
    end
    
    methods (Static, Access = private)
        function sigs = formatSignals(sigs)
            if isvector(sigs) && isrow(sigs)
                sigs = sigs(:);
            end
        end
        
        function [fig, axList] = prepareFigure(fig, numSignals, mode)
            if isempty(fig) || ~isgraphics(fig, 'figure')
                fig = figure();
            end
            
            axList = gobjects(numSignals, 1);
            
            if strcmpi(mode, 'overlay')
                ax = gca(fig);
                hold(ax, 'on');
                for i = 1:numSignals
                    axList(i) = ax;
                end
            elseif strcmpi(mode, 'subplot')
                clf(fig);
                cols = ceil(sqrt(numSignals));
                rows = ceil(numSignals / cols);
                for i = 1:numSignals
                    axList(i) = subplot(rows, cols, i, 'Parent', fig);
                    hold(axList(i), 'on');
                end
            else
                error('Visualizer:InvalidMode', 'Nieznany tryb wyswietlania. Uzyj ''overlay'' lub ''subplot''.');
            end
        end
        
        function addLegendOverlay(axList, numSignals, mode)
            if strcmpi(mode, 'overlay') && numSignals > 1
                labels = arrayfun(@(x) sprintf('Sygnal %d', x), 1:numSignals, 'UniformOutput', false);
                legend(axList(1), labels);
            end
        end
    end
end