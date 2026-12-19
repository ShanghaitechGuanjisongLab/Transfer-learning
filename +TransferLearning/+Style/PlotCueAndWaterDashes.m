function PlotCueAndWaterDashes()
eventLines(1) = xline( 0, 'LineWidth', 0.5, 'HandleVisibility', 'off', 'Tag', 'EventDash',LineStyle='--');
eventLines(2) = xline( 1, 'LineWidth', 0.5, 'HandleVisibility', 'off', 'Tag', 'EventDash',LineStyle='--');
eventLines(1).Color = [0.35 0.35 0.35];
eventLines(2).Color = [0.80 0.20 0.15];
for eventLine = eventLines(:).'
	setappdata(eventLine, 'TransferLearningPreserveLineWidth', true);
end
end