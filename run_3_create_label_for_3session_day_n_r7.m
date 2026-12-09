clear all;
close all;
%%


p.subNum =67


day_list = [2 3];
% p.dayNum =3; % day2 day3

for dayNum = day_list
    p.dayNum = dayNum
repeat_time =1
image_use_per_day=100

p.root = pwd;
if ~exist([p.root, '/data/'], 'dir')
    mkdir([p.root, '/data/']);
end

mkdir([p.root, '/data/s', num2str(p.subNum)]);

%% check have file
fName_check_1 = [p.root,'/data/s',num2str(p.subNum),'/sbj',num2str(p.subNum),'_day',num2str(p.dayNum),'_session1' ,'_label.mat'];
fName_check_2 = [p.root,'/data/s',num2str(p.subNum),'/sbj',num2str(p.subNum),'_day',num2str(p.dayNum),'_session2' ,'_label.mat'];
fName_check_3 = [p.root,'/data/s',num2str(p.subNum),'/sbj',num2str(p.subNum),'_day',num2str(p.dayNum),'_session3' ,'_label.mat'];
fName_check_4 = [p.root,'/data/s',num2str(p.subNum),'/sbj',num2str(p.subNum),'_day',num2str(p.dayNum),'_session4' ,'_label.mat'];

if exist(fName_check_1, 'file')
    disp('Have file session1 laew na dont run it again !!!!!!');
    
elseif exist(fName_check_2, 'file')
    disp('Have file session2 laew na dont run it again !!!!!!');
    
elseif exist(fName_check_3, 'file')
    disp('Have file session3 laew na dont run it again !!!!!!');
    
elseif exist(fName_check_4, 'file')
    disp('Have file session4 laew na dont run it again !!!!!!');
    
else
    
    disp('set block jaaa');
    
%% load data

for session_num = 1:4

    p.session_num  = session_num ;
    
% condition_order = repmat([1:16 81:96 171:186 241:256 3001:3032], [1, 4*2]);

data_load = load(fullfile('data',['s',num2str(p.subNum)],['analys_food_selected_sbj',num2str(p.subNum),'.mat']), 'p');

p.list_food_positive_name_img_half = data_load.p.list_food_positive_name_img(p.dayNum-1:2:100) ;

p.list_food_positive_score_half = data_load.p.list_food_positive_score(p.dayNum-1:2:100)  ;

p.list_food_neutral_name_img_half = data_load.p.list_food_neutral_name_img(p.dayNum-1:2:100)  ;

p.list_food_neutral_score_half = data_load.p.list_food_neutral_score(p.dayNum-1:2:100)  ;

p.list_non_food_positive_name_img_half = data_load.p.list_non_food_positive_name_img(p.dayNum-1:2:100)  ;
p.list_non_food_positive_score_half = data_load.p.list_non_food_positive_score(p.dayNum-1:2:100)  ;

p.list_non_food_neutral_name_img_half = data_load.p.list_non_food_neutral_name_img(p.dayNum-1:2:100)  ;
p.list_non_food_neutral_score_half = data_load.p.list_non_food_neutral_score(p.dayNum-1:2:100)  ;






%%
name_img_use = repmat([                                
                        p.list_food_positive_name_img_half   ...
                        p.list_food_neutral_name_img_half      ...
                        p.list_non_food_positive_name_img_half...
                        p.list_non_food_neutral_name_img_half  ...

                        ], [1, repeat_time]);
                    
score_img_use = repmat([                                
                        p.list_food_positive_score_half     ...
                        p.list_food_neutral_score_half      ...
                        p.list_non_food_positive_score_half ...
                        p.list_non_food_neutral_score_half ...

                        ], [1, repeat_time]);




image_label = repmat([p.dayNum-1:2:image_use_per_day p.dayNum-1:2:image_use_per_day p.dayNum-1:2:image_use_per_day p.dayNum-1:2:image_use_per_day ], [1, repeat_time]);
image_type_food_nonfood_ntg = repmat([ones(1, image_use_per_day) ones(1, image_use_per_day)*2 ], [1, repeat_time]);
appeal_type_postive_neutral_ntg = repmat([ones(1, image_use_per_day/2) ones(1, image_use_per_day/2)*2 ones(1, image_use_per_day/2) ones(1, image_use_per_day/2)*2 ], [1, repeat_time]);



s.trial_order = Shuffle(1:numel(image_label));
s.image_label = image_label(s.trial_order); 
s.image_type_food_nonfood_ntg = image_type_food_nonfood_ntg(s.trial_order); 
s.appeal_type_postive_neutral_ntg = appeal_type_postive_neutral_ntg(s.trial_order); 

s.name_img_use = name_img_use(s.trial_order);
s.score_img_use = score_img_use(s.trial_order);


b.trial_order = cell(1,4);
b.image_label = cell(1,4);
b.image_type_food_nonfood_ntg = cell(1,4);
b.appeal_type_postive_neutral_ntg = cell(1,4);

figure();
hold on;
plot(image_label)
plot(image_type_food_nonfood_ntg)
plot(appeal_type_postive_neutral_ntg)
plot(s.trial_order)
legend('image', 'food-nonfood', 'positive-neutral','trial order')
hold off;

for i = 1:4
    disp(1+50*(i-1):50*(i))
    disp("---------------")
    b.trial_order{i} =  s.trial_order(1+50*(i-1):50*(i));

    b.image_label{i}  = s.image_label(1+50*(i-1):50*(i));
    
    b.image_type_food_nonfood_ntg{i} = s.image_type_food_nonfood_ntg(1+50*(i-1):50*(i));
    b.appeal_type_postive_neutral_ntg{i} = s.appeal_type_postive_neutral_ntg(1+50*(i-1):50*(i));
   
    b.name_img_use{i} = s.name_img_use(1+50*(i-1):50*(i));
    b.score_img_use{i} = s.score_img_use(1+50*(i-1):50*(i));
    
end


fName = [p.root,'/data/s',num2str(p.subNum),'/sbj',num2str(p.subNum),'_day',num2str(p.dayNum),'_session' ,num2str(p.session_num),'_label.mat'];
save(fName ,'p','b','s');
disp(p.session_num)


end
end
end