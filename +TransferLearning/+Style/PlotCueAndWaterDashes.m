function PlotCueAndWaterDashes(ax, yRange)
figureHandle = ancestor(ax, 'figure');
axesPosition = hgconvertunits(figureHandle, ax.Position, ax.Units, 'centimeters', ax.Parent);
unitsPerCm = diff(ylim(ax)) / axesPosition(4);
dashLength = 0.09 * unitsPerCm;
gapLength = 0.045 * unitsPerCm;
dashStarts = yRange(1):(dashLength + gapLength):yRange(2);
dashEnds = min(dashStarts + dashLength, yRange(2));
dashY = [dashStarts; dashEnds; nan(size(dashStarts))];
cueX = zeros(numel(dashY), 1);

eventLines = plot(ax, cueX, dashY(:), cueX + 1, dashY(:), ...
	'LineStyle', '-', 'LineWidth', 0.5, 'HandleVisibility', 'off', 'Tag', 'EventDash');
eventLines(1).Color = [0.35 0.35 0.35];
eventLines(2).Color = [0.80 0.20 0.15];
for eventLine = eventLines(:).'
	setappdata(eventLine, 'TransferLearningPreserveLineWidth', true);
end
end