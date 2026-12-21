function [Time,Vact,Fact] = importPMUEvents(filePattern,fileIdx,selectedCode)
%IMPORTPMUEVENTS Read selected CSV recordings and align their event times.
% Files are indexed in directory order. Time zero is the sample immediately
% before the first nominal-bound excursion, or the first sample if no earlier
% sample exists (including recordings with no excursion).

filesList = dir(filePattern);
Time = cell(1,numel(fileIdx)); Vact = Time; Fact = Time;
for i = 1:numel(fileIdx)
    file = filesList(fileIdx(i));
    dataMeas = readtable(fullfile(file.folder,file.name));
    Time{i} = dataMeas.Time;
    Vact{i} = dataMeas.V;
    Fact{i} = dataMeas.F;

    findEvent = find(Vact{i} > selectedCode.HVRT.V(1) | Vact{i} < selectedCode.LVRT.V(1) |...
        Fact{i} > selectedCode.HFRT.F(1) | Fact{i} < selectedCode.LFRT.F(1),1,'first');
    if isempty(findEvent)
        iEvent = 1;
    else
        iEvent = max(1,findEvent-1);
    end
    Time{i} = Time{i} - Time{i}(iEvent);
end
end
