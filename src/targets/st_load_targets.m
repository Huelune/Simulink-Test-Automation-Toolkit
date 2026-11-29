function T = st_load_targets(onlyEnabled)
%ST_LOAD_TARGETS Read and normalize the management Excel Targets sheet.
%
% Required logical columns (aliases accepted):
%   CUTName, CUTPath, HarnessName, TestCaseName
% Optional:
%   No, Enabled, SldvMode, SldvDataFile, DataFileFormat,
%   MatVariableName, SldvTestCases, ExpectedUpdateMode, DefectInputScenario,
%   CoverageFilterMode, CoverageFilterAction, CoverageFilterRationale,
%   CoverageBoundaryMode,
%   PreparationMode, PreparationFromStage, CaseId (UID)
%
% Important:
% - readtable trims leading and trailing whitespace from every text cell
%   (WhitespaceRule defaults to 'trim'), so CUTName and CUTPath arrive
%   trimmed. A stray space at the end of a cell is harmless, but a block
%   whose real name ends in a space cannot be reached from the workbook:
%   its CUTPath fails pre-validation.
% - HarnessName and TestCaseName are trimmed again explicitly.
% - Empty-row detection uses trimmed copies, so whitespace-only rows are
%   treated as empty.

if nargin < 1
    cfg = st_config();
    onlyEnabled = cfg.OnlyEnabled;
else
    cfg = st_config();
end

if ~isfile(cfg.ManagementExcel)
    error('Management Excel not found: %s', cfg.ManagementExcel);
end

raw = readtable(cfg.ManagementExcel, ...
    'Sheet', cfg.ManagementSheet, ...
    'TextType', 'string', ...
    'VariableNamingRule', 'preserve');

if isempty(raw)
    error('Targets sheet is empty: %s', cfg.ManagementSheet);
end

names = raw.Properties.VariableNames;

idxCUTName = find_column(names, ...
    {'CUTName','ModelName','모델명','CUT','대상모델명'});

idxCUTPath = find_column(names, ...
    {'CUTPath','Path','path','경로','모델경로'});

idxHarness = find_column(names, ...
    {'HarnessName','Harness','하네스명'});

idxTestCase = find_column(names, ...
    {'TestCaseName','TestCase','TCName','테스트케이스명'});

idxNo = find_column_optional(names, ...
    {'No','번호','Number','순번'});

idxEnabled = find_column_optional(names, ...
    {'Enabled','사용','사용여부','활성','활성화'});

idxSldvMode = find_column_optional(names, ...
    {'SldvMode','SLDVMode','SLDV Mode'});

idxSldvDataFile = find_column_optional(names, ...
    {'SldvDataFile','SLDVDataFile','SLDV Data File'});

idxDataFileFormat = find_column_optional(names, ...
    {'DataFileFormat','Data File Format','데이터파일형식'});

idxMatVariableName = find_column_optional(names, ...
    {'MatVariableName','MATVariableName','MAT Variable Name','MAT변수명'});

idxSldvTestCases = find_column_optional(names, ...
    {'SldvTestCases','SLDVTestCases','SLDV Test Cases','SLDV테스트케이스'});

idxExpectedUpdateMode = find_column_optional(names, ...
    {'ExpectedUpdateMode','Expected Update Mode','기대값갱신모드'});
idxDefectInputScenario = find_column_optional(names, ...
    {'DefectInputScenario','Defect Input Scenario','결함입력시나리오'});

idxCoverageFilterMode = find_column_optional(names, ...
    {'CoverageFilterMode','Coverage Filter Mode','커버리지필터모드'});

idxCoverageFilterAction = find_column_optional(names, ...
    {'CoverageFilterAction','Coverage Filter Action','커버리지필터동작'});

idxCoverageFilterRationale = find_column_optional(names, ...
    {'CoverageFilterRationale','Coverage Filter Rationale','커버리지필터사유'});

idxCoverageBoundaryMode = find_column_optional(names, ...
    {'CoverageBoundaryMode','Coverage Boundary Mode','커버리지경계모드'});

idxPreparationMode = find_column_optional(names, ...
    {'PreparationMode','Preparation Mode','준비실행모드'});

idxPreparationFromStage = find_column_optional(names, ...
    {'PreparationFromStage','Preparation From Stage','준비시작단계'});

CUTName = string(raw{:, idxCUTName});
CUTPath = string(raw{:, idxCUTPath});
HarnessName = string(raw{:, idxHarness});
TestCaseName = string(raw{:, idxTestCase});

% readtable already trimmed these; only normalize missing values.
CUTName(ismissing(CUTName)) = '';
CUTPath(ismissing(CUTPath)) = '';

% Generated identifiers keep the legacy whitespace trimming behavior.
HarnessName = strtrim(HarnessName);
TestCaseName = strtrim(TestCaseName);

HarnessName(ismissing(HarnessName)) = '';
TestCaseName(ismissing(TestCaseName)) = '';

n = height(raw);

SldvMode = repmat("OFF", n, 1);

if ~isempty(idxSldvMode)
    SldvMode = upper(strtrim(string(raw{:, idxSldvMode})));
    SldvMode(ismissing(SldvMode) | strlength(SldvMode) == 0) = "OFF";
end

SldvDataFile = strings(n,1);

if ~isempty(idxSldvDataFile)
    SldvDataFile = strtrim(string(raw{:, idxSldvDataFile}));
    SldvDataFile(ismissing(SldvDataFile)) = "";
end

ExpectedUpdateMode = repmat("DEFAULT", n, 1);

if ~isempty(idxExpectedUpdateMode)
    ExpectedUpdateMode = string(raw{:, idxExpectedUpdateMode});
end

% Kept as text; the value is validated where the defect iterations are built.
DefectInputScenario = strings(n, 1);

if ~isempty(idxDefectInputScenario)
    % An all-numeric column is read as double; empty cells arrive as NaN.
    temp = raw{:, idxDefectInputScenario};
    if isnumeric(temp)
        valid = ~isnan(temp);
        DefectInputScenario(valid) = string(temp(valid));
    else
        DefectInputScenario = strtrim(string(temp));
        DefectInputScenario(ismissing(DefectInputScenario)) = "";
    end
end

CoverageFilterMode = repmat("OFF", n, 1);
CoverageFilterAction = strings(n, 1);
CoverageFilterRationale = strings(n, 1);
CoverageBoundaryMode = repmat("OFF", n, 1);

if ~isempty(idxCoverageFilterMode)
    CoverageFilterMode = string(raw{:, idxCoverageFilterMode});
end
if ~isempty(idxCoverageFilterAction)
    CoverageFilterAction = string(raw{:, idxCoverageFilterAction});
end
if ~isempty(idxCoverageFilterRationale)
    CoverageFilterRationale = string(raw{:, idxCoverageFilterRationale});
end

DataFileFormat = repmat("SLDV", n, 1);
if ~isempty(idxDataFileFormat)
    DataFileFormat = string(raw{:, idxDataFileFormat});
end
DataFileFormat = upper(strtrim(DataFileFormat));
DataFileFormat(ismissing(DataFileFormat) | strlength(DataFileFormat) == 0) = "SLDV";

MatVariableName = strings(n,1);
if ~isempty(idxMatVariableName)
    MatVariableName = strtrim(string(raw{:, idxMatVariableName}));
    MatVariableName(ismissing(MatVariableName)) = "";
end
% A cell holding one number is read as double by readtable, so an all-numeric
% column arrives as NaN for empty cells. Empty and NaN both mean "every
% TestCase"; the text is validated and normalized once the modes are known.
SldvTestCases = strings(n,1);
if ~isempty(idxSldvTestCases)
    temp = raw{:, idxSldvTestCases};
    if isnumeric(temp)
        valid = ~isnan(temp);
        SldvTestCases(valid) = string(temp(valid));
    else
        SldvTestCases = strtrim(string(temp));
        SldvTestCases(ismissing(SldvTestCases)) = "";
    end
end
if ~isempty(idxCoverageBoundaryMode)
    CoverageBoundaryMode = string(raw{:, idxCoverageBoundaryMode});
end

PreparationMode = repmat("DEFAULT", n, 1);
if ~isempty(idxPreparationMode)
    PreparationMode = upper(strtrim(string(raw{:, idxPreparationMode})));
    PreparationMode(ismissing(PreparationMode) | ...
        strlength(PreparationMode) == 0) = "DEFAULT";
end

PreparationFromStage = repmat("DEFAULT", n, 1);
if ~isempty(idxPreparationFromStage)
    PreparationFromStage = ...
        upper(strtrim(string(raw{:, idxPreparationFromStage})));
    PreparationFromStage(ismissing(PreparationFromStage) | ...
        strlength(PreparationFromStage) == 0) = "DEFAULT";
end

No = (1:n)';

if ~isempty(idxNo)

    temp = raw{:, idxNo};

    if isnumeric(temp)

        valid = ~isnan(temp);
        No(valid) = temp(valid);

    else

        tempNum = str2double(string(temp));
        valid = ~isnan(tempNum);
        No(valid) = tempNum(valid);
    end
end

Enabled = true(n,1);

if ~isempty(idxEnabled)

    temp = raw{:, idxEnabled};

    if islogical(temp)

        Enabled = temp;

    elseif isnumeric(temp)

        Enabled = temp ~= 0;

    else

        s = lower(strtrim(string(temp)));

        Enabled = ismember( ...
            s, ...
            {'true','1','yes','y','on','사용','o'});
    end
end

% Drop completely empty rows, but keep partially invalid rows for
% validation. Use trimmed copies only for the emptiness decision.
keep = ...
    ~(strlength(strtrim(CUTName)) == 0 & ...
      strlength(strtrim(CUTPath)) == 0 & ...
      strlength(strtrim(HarnessName)) == 0 & ...
      strlength(strtrim(TestCaseName)) == 0);

No = No(keep);
Enabled = Enabled(keep);
CUTName = CUTName(keep);
CUTPath = CUTPath(keep);
HarnessName = HarnessName(keep);
TestCaseName = TestCaseName(keep);
SldvMode = SldvMode(keep);
SldvDataFile = SldvDataFile(keep);
DataFileFormat = DataFileFormat(keep);
MatVariableName = MatVariableName(keep);
SldvTestCases = SldvTestCases(keep);
ExpectedUpdateMode = ExpectedUpdateMode(keep);
DefectInputScenario = DefectInputScenario(keep);
CoverageFilterMode = CoverageFilterMode(keep);
CoverageFilterAction = CoverageFilterAction(keep);
CoverageFilterRationale = CoverageFilterRationale(keep);
CoverageBoundaryMode = CoverageBoundaryMode(keep);
PreparationMode = PreparationMode(keep);
PreparationFromStage = PreparationFromStage(keep);

% A '/' inside the CUT name must be doubled in the path. Do it here, where
% both columns are available, so every consumer downstream receives the
% Simulink notation without needing the name.
CUTPath = st_escape_cut_name_in_path(CUTPath, CUTName);

DataFileFormat = st_resolve_data_file_formats(SldvMode, DataFileFormat);
MatVariableName(~(SldvMode == "FILE" & DataFileFormat == "MAT")) = "";

% SldvTestCases picks TestCases out of an sldvData structure, so it only
% means something for GENERATE and FILE+SLDV rows. It is inert elsewhere,
% like MatVariableName. Normalize the text here so that "3, 1" and "1,3"
% fingerprint and match the manifest identically.
SldvTestCases(~(ismember(SldvMode, ["FILE", "GENERATE"]) & ...
    DataFileFormat == "SLDV")) = "";
for i = 1:numel(SldvTestCases)
    if strlength(SldvTestCases(i)) == 0
        continue;
    end
    try
        [~, ~, normalized] = st_select_sldv_test_cases(SldvTestCases(i));
    catch ME
        error(ME.identifier, ...
            'Row No=%g (%s): %s', No(i), char(CUTName(i)), ME.message);
    end
    SldvTestCases(i) = string(normalized);
end

[CoverageFilterMode, CoverageFilterAction, CoverageFilterRationale] = ...
    st_resolve_coverage_filter_settings( ...
        CoverageFilterMode, CoverageFilterAction, ...
        CoverageFilterRationale);
CoverageBoundaryMode = st_resolve_coverage_boundary_modes( ...
    CoverageBoundaryMode);

ExpectedUpdateMode = ...
    st_resolve_expected_update_modes( ...
        ExpectedUpdateMode, ...
        cfg.ExpectedUpdateMode);

validPreparationModes = ["DEFAULT", "AUTO", "FORCE"];
invalidPreparationModes = ...
    ~ismember(PreparationMode, validPreparationModes);
if any(invalidPreparationModes)
    error('simtest:InvalidPreparationMode', ...
        'PreparationMode must be DEFAULT, AUTO, or FORCE: %s', ...
        char(strjoin(unique(PreparationMode(invalidPreparationModes)), ', ')));
end

validPreparationStages = [ ...
    "DEFAULT", "START", "HARNESS", "SLDV", "HARNESS_CONFIG", ...
    "SIGNAL_EDITOR", "ASSESSMENT", "TEST_MANAGER", "ALIGNMENT"];
if any(PreparationFromStage == "COVERAGE_FILTER")
    error('simtest:RemovedPreparationStage', ...
        ['COVERAGE_FILTER is no longer a preparation stage. Change the ' ...
         'PreparationFromStage cell to TEST_MANAGER; coverage filters ' ...
         'are generated by whoever executes.']);
end
invalidPreparationStages = ...
    ~ismember(PreparationFromStage, validPreparationStages);
if any(invalidPreparationStages)
    error('simtest:InvalidPreparationFromStage', ...
        'Invalid PreparationFromStage: %s', ...
        char(strjoin(unique(PreparationFromStage( ...
            invalidPreparationStages)), ', ')));
end

T = table( ...
    Enabled, ...
    No, ...
    CUTName, ...
    CUTPath, ...
    HarnessName, ...
    TestCaseName, ...
    SldvMode, ...
    SldvDataFile, ...
    DataFileFormat, ...
    MatVariableName, ...
    SldvTestCases, ...
    ExpectedUpdateMode, ...
    DefectInputScenario, ...
    CoverageFilterMode, ...
    CoverageFilterAction, ...
    CoverageFilterRationale, ...
    CoverageBoundaryMode, ...
    PreparationMode, ...
    PreparationFromStage);

fields = {'TestPreparationSource','SourceCUTPath','SourceHarnessName'};
for k = 1:numel(fields)
    idx = find_column_optional(names, fields(k));
    values = strings(height(raw),1);
    if ~isempty(idx), values = string(raw{:,idx}); end
    values(ismissing(values)) = "";
    T.(fields{k}) = values(keep);
end
% CaseId is the ID the final document shows. Filled, it replaces the ID
% read from TestCaseName ({CUT}_{ID}); for test cases named otherwise.
idxCaseId = find_column_optional(names, {'CaseId','Case ID','UID','케이스ID'});
CaseId = strings(height(raw),1);
if ~isempty(idxCaseId), CaseId = strtrim(string(raw{:,idxCaseId})); end
CaseId(ismissing(CaseId)) = "";
T.CaseId = CaseId(keep);
T = st_resolve_harness_clone_settings(T);

if onlyEnabled
    T = T(T.Enabled, :);
end
T = st_target_scope('filter', T);

end


function idx = find_column(names, aliases)

idx = find_column_optional(names, aliases);

if isempty(idx)
    error( ...
        'Required Excel column not found. Accepted names: %s', ...
        strjoin(aliases, ', '));
end

end


function idx = find_column_optional(names, aliases)

idx = [];

normalizedNames = ...
    cellfun( ...
        @(x) lower(strtrim(x)), ...
        names, ...
        'UniformOutput', false);

normalizedAliases = ...
    cellfun( ...
        @(x) lower(strtrim(x)), ...
        aliases, ...
        'UniformOutput', false);

for k = 1:numel(normalizedAliases)

    p = find( ...
        strcmp(normalizedNames, normalizedAliases{k}), ...
        1, ...
        'first');

    if ~isempty(p)
        idx = p;
        return;
    end
end

end
