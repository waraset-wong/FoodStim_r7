%% rename_and_append_images_multi.m
% Combine images from multiple source folders into one destination
% Files renamed as image_use_###.png
% Automatically continues numbering from the highest existing index
% Supports png/jpg (case-insensitive)
% Resize output to 500x500

clear;

%% ===== USER SETTINGS =====
% srcFolders = {'Food_images','Food_thai_1','Food_thai_2'};
% srcFolders = {'Food_unappeal'};
%% order 
%   Food positive appeal        ->  image_use_001 - 120
%   Food Neutral appeal         ->  image_use_121 - 240 
%   Non-Food positive appeal    ->  image_use_241 - 360
%   Non-Food neutral appeal     ->  image_use_360 - 480
for type_pic = 1:4

    if type_pic == 1
        srcFolders = {'use_r3/food positive appeal'};
    elseif type_pic == 2 
        srcFolders = {'use_r3/food neutral appeal'};
    elseif type_pic == 3
        srcFolders = {'use_r3/non food positive appeal'};
    elseif type_pic == 4
        srcFolders = {'use_r3/non food neutral appeal'};

    end


dstFolder  = 'test_6_data_base';

targetSize = [500 500];   % <-- resize here
%% =========================

%% Validate source folders
for f = 1:numel(srcFolders)
    folder = srcFolders{f};
    assert(exist(folder,'dir')==7, "Missing folder: %s", folder);
end

%% Ensure destination exists
if ~exist(dstFolder,'dir')
    mkdir(dstFolder);
end

%% Collect image files from all source folders
files = [];

for f = 1:numel(srcFolders)

    folder = srcFolders{f};

    files = [files; dir(fullfile(folder,'*.png'))]; %#ok<AGROW>
    files = [files; dir(fullfile(folder,'*.PNG'))]; %#ok<AGROW>
    files = [files; dir(fullfile(folder,'*.jpg'))]; %#ok<AGROW>
    files = [files; dir(fullfile(folder,'*.JPG'))]; %#ok<AGROW>

end

% --- ADD THIS ---
isMeta = startsWith({files.name}, '._');
files  = files(~isMeta);

% Remove duplicates (case-insensitive)
[~, ia] = unique(lower({files.name}), 'stable');
files = files(ia);

% Natural numeric sort by number in filename
tokens = regexp({files.name}, '\d+', 'match', 'once');
nums = nan(size(tokens));

for k = 1:numel(tokens)
    if ~isempty(tokens{k})
        nums(k) = str2double(tokens{k});
    end
end

[~, order] = sort(nums);
files = files(order);

fprintf('Found %d images\n', numel(files));

%% Determine next index from destination folder
existing = dir(fullfile(dstFolder,'image_use_*.png'));

if isempty(existing)
    nextIndex = 1;
else
    nums = [];
    for k = 1:numel(existing)
        t = regexp(existing(k).name,'image_use_(\d+)\.png','tokens');
        if ~isempty(t)
            nums(end+1) = str2double(t{1}{1}); %#ok<SAGROW>
        end
    end
    nextIndex = max(nums) + 1;
end

fprintf('Starting index = %d\n\n', nextIndex);

%% Resize + write PNG
for i = 1:numel(files)

    newIdx  = nextIndex + i - 1;

    oldName = fullfile(files(i).folder, files(i).name);
    newName = fullfile(dstFolder, sprintf('image_use_%03d.png', newIdx));

    fprintf('[%d/%d] %s -> %s\n', ...
        i, numel(files), files(i).name, newName);
    drawnow;

    try
        img = imread(oldName);
        img = imresize(img, targetSize);   % resize to 500x500
        imwrite(img, newName, 'png');
    catch ME
        warning('Failed: %s', ME.message);
    end

end

fprintf('\nDone. %d images resized and appended.\n', numel(files));
end