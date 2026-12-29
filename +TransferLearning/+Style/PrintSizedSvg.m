function SvgPath = PrintSizedSvg(Fig, FileName, CanvasSizeMm)
arguments
	Fig (1,1) matlab.ui.Figure
	FileName {mustBeTextScalar}
	CanvasSizeMm (1,2) double {mustBeFinite, mustBePositive}
end

CanvasSizeCm = CanvasSizeMm / 10;
Fig.PaperUnits = 'centimeters';
Fig.PaperSize = CanvasSizeCm;
Fig.PaperPosition = [0, 0, CanvasSizeCm];
Fig.PaperPositionMode = 'manual';
SvgPath = TransferLearning.StandardFigureSvgPath(FileName);
print(Fig, SvgPath, '-dsvg');

Document = xmlread(SvgPath);
Root = Document.getDocumentElement();
Root.setAttribute('width', sprintf('%gmm', CanvasSizeMm(1)));
Root.setAttribute('height', sprintf('%gmm', CanvasSizeMm(2)));
Root.setAttribute('viewBox', sprintf('0 0 %.12g %.12g', CanvasSizeMm * 72 / 25.4));
writelines(string(xmlwrite(Document)), SvgPath, Encoding='UTF-8');
end