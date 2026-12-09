clear all;
close all;

% figure; 
% p = inputGrid
% figure; 




clear all;
close all;
%%
p.subNum = 14;


y_limit  = 512;
block_use = 8

p.root = pwd;
if ~exist([p.root, '/data/'], 'dir')
    mkdir([p.root, '/data/']);
end

mkdir([p.root, '/data/s', num2str(p.subNum)]);
fName = [p.root,'/data/s', num2str(p.subNum), '/analys_food_selected','_sbj',  num2str(p.subNum),'.mat'];





answer_order_name_food_correct =      [];
answer_order_name_non_food_correct =  [];
answer_appeal_rate_food =             [];
answer_appeal_rate_non_food =         [];


for a = 1:block_use
data_load_food_select = load(fullfile('data',['s',num2str(p.subNum)],['food_select_sbj',num2str(p.subNum),'_session1_block',num2str(a),'.mat']), 'p');

answer_order_name_food_correct =       [answer_order_name_food_correct        data_load_food_select.p.answer_order_name_food_correct];
answer_order_name_non_food_correct =   [answer_order_name_non_food_correct    data_load_food_select.p.answer_order_name_non_food_correct];

answer_appeal_rate_food =              [answer_appeal_rate_food               data_load_food_select.p.answer_appeal_rate_food];
answer_appeal_rate_non_food =          [answer_appeal_rate_non_food           data_load_food_select.p.answer_appeal_rate_non_food];

end

scrole_rate = -(-4:4);
sort_appeal_order_name_food = [];
sort_appeal_order_score_food = [];

sort_appeal_order_name_non_food = [];
sort_appeal_order_score_non_food = [];

for j = 1:numel(scrole_rate)
    for i = 1:numel(answer_order_name_food_correct)
%         scrole_rate(j)
        if answer_appeal_rate_food(i) == scrole_rate(j)
%             sort_appeal_order_name.append(answer_order_name_food_correct(i))
            sort_appeal_order_name_food = [sort_appeal_order_name_food        answer_order_name_food_correct(i)];
            sort_appeal_order_score_food = [sort_appeal_order_score_food    answer_appeal_rate_food(i)];
        
        end
    end
        
    for k = 1:numel(answer_order_name_non_food_correct)
        if answer_appeal_rate_non_food(k) == scrole_rate(j)
            sort_appeal_order_name_non_food = [sort_appeal_order_name_non_food        answer_order_name_non_food_correct(k)];
            sort_appeal_order_score_non_food = [sort_appeal_order_score_non_food    answer_appeal_rate_non_food(k)];
            
        end
        
    end
end



p.sort_appeal_order_name_food = sort_appeal_order_name_food;
p.sort_appeal_order_score_food = sort_appeal_order_score_food;

p.sort_appeal_order_name_non_food = sort_appeal_order_name_non_food;
p.sort_appeal_order_score_non_food = sort_appeal_order_score_non_food;


ratings = -4:4;
p.ratings = -4:4;


%% check have file


if exist(fName, 'file')

    disp('Have file leaw na plot graph only !!!!!!');
    
    data_load = load(fullfile('data',['s',num2str(p.subNum)],['analys_food_selected_sbj',num2str(p.subNum),'.mat']), 'p');

    
    
    p.list_food_positive_name_img = data_load.p.list_food_positive_name_img ;
    p.list_food_positive_score = data_load.p.list_food_positive_score  ;

    p.list_food_neutral_name_img = data_load.p.list_food_neutral_name_img  ;
    p.list_food_neutral_score  = data_load.p.list_food_neutral_score ;

    p.list_non_food_positive_name_img = data_load.p.list_non_food_positive_name_img  ;
    p.list_non_food_positive_score = data_load.p.list_non_food_positive_score ;

    p.list_non_food_neutral_name_img = data_load.p.list_non_food_neutral_name_img  ;
    p.list_non_food_neutral_score = data_load.p.list_non_food_neutral_score ;

    
    
    
%% plot 1st figure graph all data
counts_food = histcounts(p.sort_appeal_order_score_food,     -4.5:1:4.5);
counts_non  = histcounts(p.sort_appeal_order_score_non_food, -4.5:1:4.5);



    figure;

    % 1st graph food distribution
    subplot(2,1,1);
    b1 = bar(ratings, counts_food, 'FaceColor', 'g');
    title('Food Rating Distribution');
    ylabel('Count');
    ylim([0 y_limit]);
    xline(0,'k--');

    for i = 1:length(ratings)
        text(ratings(i), counts_food(i), num2str(counts_food(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'FontSize',10);
    end

    % 2nd graph non-food distribution
    subplot(2,1,2);
    b2 = bar(ratings, counts_non, 'FaceColor', 'r');
    title('Non-food Rating Distribution');
    xlabel('Rating');
    ylabel('Count');
    ylim([0 y_limit]);
    xline(0,'k--');

    for i = 1:length(ratings)
        text(ratings(i), counts_non(i), num2str(counts_non(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'FontSize',10);
    end
    
else 
    
    disp('Select 32 order food non-food possitive neutral !!!!!!!!!!!!!!!');

%% plot 1st figure graph all data
counts_food = histcounts(p.sort_appeal_order_score_food,     -4.5:1:4.5);
counts_non  = histcounts(p.sort_appeal_order_score_non_food, -4.5:1:4.5);



    figure;

    % 1st graph food distribution
    subplot(2,1,1);
    b1 = bar(ratings, counts_food, 'FaceColor', 'g');
    title('Food Rating Distribution');
    ylabel('Count');
    ylim([0 y_limit]);
    xline(0,'k--');

    for i = 1:length(ratings)
        text(ratings(i), counts_food(i), num2str(counts_food(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'FontSize',10);
    end

    % 2nd graph non-food distribution
    subplot(2,1,2);
    b2 = bar(ratings, counts_non, 'FaceColor', 'r');
    title('Non-food Rating Distribution');
    xlabel('Rating');
    ylabel('Count');
    ylim([0 y_limit]);
    xline(0,'k--');

    for i = 1:length(ratings)
        text(ratings(i), counts_non(i), num2str(counts_non(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'FontSize',10);
    end
    
%% call inputgrid

select_index = inputGrid_for_run_2_r6();

    
 %% neutral   
    food_neu_name = [];
    food_neu_rate = [];
    non_neu_name = [];
    non_neu_rate = [];

    for n_i = 1:numel(select_index(:,1))
%         n_i
        ratings = -4:4;
        arr_food = sort_appeal_order_name_food(sort_appeal_order_score_food ==  ratings(n_i));
        arr_non_food = sort_appeal_order_name_non_food(sort_appeal_order_score_non_food ==  ratings(n_i));
    %     idx = randperm(numel(arr), neutral_number_of_0)
%         idx_ = 1:select_index(n_i,1)
        idx_food = randperm(numel(arr_food), select_index(n_i,1))
        idx_non_food = randperm(numel(arr_non_food), select_index(n_i,1))
        if select_index(n_i,1) ~= 0

            food_neu_name = [food_neu_name arr_food(idx_food)]
            non_neu_name = [non_neu_name arr_non_food(idx_non_food)]
        end
    end
%     food_neu_name
%     non_neu_name
    
    for n_i_2 = 1:numel(food_neu_name)
        food_neu_rate = [food_neu_rate (sort_appeal_order_score_food(sort_appeal_order_name_food == food_neu_name(n_i_2)))];
        non_neu_rate = [non_neu_rate (sort_appeal_order_score_non_food(sort_appeal_order_name_non_food == non_neu_name(n_i_2)))];

    end
%     food_neu_rate
%     non_neu_rate
    
    %% positive
    
    food_pos_name = [];
    food_pos_rate = [];
    non_pos_name = [];
    non_pos_rate = [];

    for p_i = 1:numel(select_index(:,2))
        p_i
        ratings = -4:4;
        arr_food = sort_appeal_order_name_food(sort_appeal_order_score_food ==  ratings(p_i));
        arr_non_food = sort_appeal_order_name_non_food(sort_appeal_order_score_non_food ==  ratings(p_i));
    %     idx = randperm(numel(arr), neutral_number_of_0)
%         idx_ = 1:select_index(n_i,1)

        idx_food = randperm(numel(arr_food), select_index(p_i,2))
        idx_non_food = randperm(numel(arr_non_food), select_index(p_i,2))
        if select_index(p_i,2) ~= 0

            food_pos_name = [food_pos_name arr_food(idx_food)]
            non_pos_name = [non_pos_name arr_non_food(idx_non_food)]
        end
    end
    food_pos_name
    non_pos_name
    
    for p_i_2 = 1:numel(food_pos_name)
        food_pos_rate = [food_pos_rate (sort_appeal_order_score_food(sort_appeal_order_name_food == food_pos_name(p_i_2)))];
        non_pos_rate = [non_pos_rate (sort_appeal_order_score_non_food(sort_appeal_order_name_non_food == non_pos_name(p_i_2)))];

    end
    food_pos_rate
    non_pos_rate
    %% save
    
    
p.list_food_positive_name_img = food_pos_name ;
p.list_food_positive_score = food_pos_rate ;

p.list_food_neutral_name_img = food_neu_name ;
p.list_food_neutral_score = food_neu_rate ;

p.list_non_food_positive_name_img = non_pos_name ;
p.list_non_food_positive_score = non_pos_rate ;

p.list_non_food_neutral_name_img = non_neu_name ;
p.list_non_food_neutral_score = non_neu_rate ;


save(fName, 'p');
end



%% plot 2nd figure graph selected data

ratings = -4:4;
bin_edges = -4.5:1:4.5;

% ===== TOTAL =====
counts_food_total = histcounts(p.sort_appeal_order_score_food, bin_edges);
counts_non_total  = histcounts(p.sort_appeal_order_score_non_food, bin_edges);

% ===== SELECTED =====
counts_food_pos = histcounts(p.list_food_positive_score, bin_edges);
counts_food_neu = histcounts(p.list_food_neutral_score, bin_edges);

counts_non_pos  = histcounts(p.list_non_food_positive_score, bin_edges);
counts_non_neu  = histcounts(p.list_non_food_neutral_score, bin_edges);

% ===== OFFSET =====
w = 0.25;
x_neu  = ratings - w;
x_pos  = ratings;
x_tot  = ratings + w;

figure;

%% graph food select
subplot(2,1,1); hold on

b_neu = bar(x_neu, counts_food_neu, w, ...
    'FaceColor',[0 0 0.8]);      % น้ำเงิน

b_pos = bar(x_pos, counts_food_pos, w, ...
    'FaceColor',[0.6 0.85 1]);   % ฟ้าอ่อน

b_tot = bar(x_tot, counts_food_total, w, ...
    'FaceColor',[0.8 0.8 0.8]);  % เทา

title('Food Distribution');
ylabel('Count');
xline(0,'k--');
xlim([-4.5 4.5])
ylim([0 y_limit]);

% ===== LABEL =====
for i = 1:length(ratings)

    % Neutral
    if counts_food_neu(i) > 0
        text(x_neu(i), counts_food_neu(i), ...
            num2str(counts_food_neu(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'Color',[0 0 0.8], ...
            'FontWeight','bold');
    end

    % Positive
    if counts_food_pos(i) > 0
        text(x_pos(i), counts_food_pos(i), ...
            num2str(counts_food_pos(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'Color',[0 0.5 0.9], ...
            'FontWeight','bold');
    end

    % Total (แบบ 12/23)
    total_sel = counts_food_pos(i) + counts_food_neu(i);
    if counts_food_total(i) > 0
        label_txt = sprintf('%d/%d', ...
            total_sel, counts_food_total(i));

        text(x_tot(i), counts_food_total(i), ...
            label_txt, ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'Color',[0.4 0.4 0.4], ...
            'FontWeight','bold');
    end
end

legend('Neutral','Positive','Total')


%% graph non food select

subplot(2,1,2); hold on

b_neu = bar(x_neu, counts_non_neu, w, ...
    'FaceColor',[0.5 0 0.7]);    % ม่วง

b_pos = bar(x_pos, counts_non_pos, w, ...
    'FaceColor',[1 0.6 0.8]);    % ชมพู

b_tot = bar(x_tot, counts_non_total, w, ...
    'FaceColor',[0.8 0.8 0.8]);  % เทา

title('Non-food Distribution');
xlabel('Rating');
ylabel('Count');
xline(0,'k--');
xlim([-4.5 4.5])
ylim([0 y_limit]);

for i = 1:length(ratings)

    if counts_non_neu(i) > 0
        text(x_neu(i), counts_non_neu(i), ...
            num2str(counts_non_neu(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'Color',[0.5 0 0.7], ...
            'FontWeight','bold');
    end

    if counts_non_pos(i) > 0
        text(x_pos(i), counts_non_pos(i), ...
            num2str(counts_non_pos(i)), ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'Color',[1 0.4 0.7], ...
            'FontWeight','bold');
    end

    total_sel = counts_non_pos(i) + counts_non_neu(i);
    if counts_non_total(i) > 0
        label_txt = sprintf('%d/%d', ...
            total_sel, counts_non_total(i));

        text(x_tot(i), counts_non_total(i), ...
            label_txt, ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','bottom', ...
            'Color',[0.4 0.4 0.4], ...
            'FontWeight','bold');
    end
end

legend('Neutral','Positive','Total')

disp("=============================================================================")
disp("Sum score Positive group: "+(sum(p.list_food_positive_score)/numel(p.list_food_positive_score)))
disp("------------------------------------------------------------------------")
disp("Sum score nuetral group: "+(sum(p.list_food_neutral_score)/numel(p.list_food_neutral_score)))
disp("=============================================================================")
