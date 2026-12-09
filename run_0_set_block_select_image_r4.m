% build an output file name and check to make sure that it does not exist already
p.root = pwd;
if ~exist([p.root, '/order_select_image/'], 'dir')
    mkdir([p.root, '/order_select_image/']);
end


for t_s = 14:14
    p.subNum = t_s;
    
%mkdir([p.root, '/order_select_image']);



order_full = 1:1024;
order_full_shuf = [Shuffle(order_full(1:512)),Shuffle(order_full(513:1024))];
nBlocks = 8;
itemsPerGroupPerBlock = 64;
groupB_offset = 512;

for b = 1:nBlocks
    startIdxA = (b-1) * itemsPerGroupPerBlock + 1;
    endIdxA = b * itemsPerGroupPerBlock;
    startIdxB = startIdxA + groupB_offset;
    endIdxB = endIdxA + groupB_offset;
    
    p.(['order_block_' num2str(b)]) = Shuffle([order_full_shuf(startIdxA:endIdxA), order_full_shuf(startIdxB:endIdxB)]);
end

fName = [p.root, '/order_select_image', '/order_food_select_image' '_sbj',  num2str(p.subNum), '.mat'];

save(fName,'p');

end
% count = sum(p.order_block_1 > 144)
% count = sum(p.order_block_1 < 144)