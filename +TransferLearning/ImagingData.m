function Imaging = ImagingData(DataSet)
Excluded = TransferLearning.ReversedBrightnessTrialUIDs(DataSet);
if isempty(Excluded)
	Imaging = DataSet;
	return;
end
Imaging = copy(DataSet);
Imaging.RemoveTrials(Excluded);
end