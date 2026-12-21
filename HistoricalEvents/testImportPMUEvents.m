function tests = testImportPMUEvents
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
testCase.TestData.folder = fileparts(mfilename('fullpath'));
oldPath = path;
addpath(testCase.TestData.folder);
testCase.TestData.restorePath = onCleanup(@() path(oldPath));
gridCodeDefinitions;
testCase.TestData.code = GridCodes.IEEE1547;
end

function testPublishedSelection(testCase)
oldFolder = cd(testCase.TestData.folder);
restoreFolder = onCleanup(@() cd(oldFolder));
selected = [1 4 7 11];
[T,V,F] = importPMUEvents(fullfile('PMU_Events','*.csv'),selected,testCase.TestData.code);
for i = 1:numel(selected)
    data = readtable(fullfile('PMU_Events',sprintf('PMU_Event_%02d.csv',selected(i))));
    verifyEqual(testCase,V{i},data.V);
    verifyEqual(testCase,F{i},data.F);
    verifyEqual(testCase,diff(T{i}),diff(data.Time),'AbsTol',1e-12);
    verifyTrue(testCase,any(T{i} == 0));
end
end

function testAbsolutePatternAndColumnSelection(testCase)
pattern = fullfile(testCase.TestData.folder,'PMU_Events','*.csv');
[T,V,F] = importPMUEvents(pattern,[11;1],testCase.TestData.code);
[expectedT,expectedV,expectedF] = importPMUEvents(pattern,[1 11],testCase.TestData.code);
verifyEqual(testCase,T,fliplr(expectedT));
verifyEqual(testCase,V,fliplr(expectedV));
verifyEqual(testCase,F,fliplr(expectedF));
end

function testFirstSampleAndNoExcursion(testCase)
folder = tempname(pwd);
mkdir(folder);
cleanupFolder = onCleanup(@() rmdir(folder,'s'));
Time = [10; 10.1; 10.2];
V = [0.5; 1; 1]; F = [60; 60; 60];
writetable(table(Time,V,F),fullfile(folder,'first_voltage.csv'));
V = [1; 1; 1]; F = [50; 60; 60];
writetable(table(Time,V,F),fullfile(folder,'first_frequency.csv'));
F = [60; 60; 60];
writetable(table(Time,V,F),fullfile(folder,'nominal.csv'));
V = [1; 0.5; 0.5];
writetable(table(Time,V,F),fullfile(folder,'second.csv'));
V = [1; 1; 0.5];
writetable(table(Time,V,F),fullfile(folder,'third.csv'));
[T,~,~] = importPMUEvents(fullfile(folder,'*.csv'),1:5,testCase.TestData.code);
for i = 1:4
    verifyEqual(testCase,T{i},Time-Time(1),'AbsTol',1e-12);
end
verifyEqual(testCase,T{5},Time-Time(2),'AbsTol',1e-12);
end
