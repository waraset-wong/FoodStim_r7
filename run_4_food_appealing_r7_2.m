
clear all;
close all;

%% get subject info
prompt = {'Subject','Day','Fasting','Session', 'Block',  'Sex', 'Hand', 'Age', 'deadline(0.2-2; start 0.6)', 'EEG or not'};

% fill in some stock answers to the gui inputeee
% boxes
% 1 session 6 blocks
defAns = {
    '45'              ...   # 'Subject'
    ,'2'              ...   # 'Day' day 2 day3
    ,'1'              ...   # 1 'Fasting' or  0 'No Fasting' 
    ,'3'              ...   # 'Session of 4'
    ,'1'              ...   # 'Block of 4'
    ,'m'              ...   # 'Sex'
    ,'r'              ...   # 'Hand'
    ,'22'             ...   # 'Age'
    ,'.6'             ...   # 'deadline(0.2-2; start 0.6)'
    ,'1'              ...   # 'EEG or not'
    }; 
mini_screen = 0; % 0 for full screen , 1 for 1/4 screen paralle watch command window
skip_self_rating = 0; % 0 for run in real experiment , 1 skip self rating for faster check

box = inputdlg(prompt,'Enter Subject Information...', 1, defAns);
if length(box)==length(defAns) % simple check for enough input, otherw ise bail out
    p.subNum=str2double(box{1});
    p.dayNum = str2double(box{2});
    p.fasting_yes_no = str2double(box{3});
    p.session_num = str2double(box{4});
    p.runNum=str2double(box{5});
    p.sex = box{6}; 
    p.hand = box{7};
    p.age = str2double(box{8});
    p.rspdeadline = str2double(box{9}); 
    p.EEG = str2double(box{10});
else % if cancel button or not enough input, then just bail
    return                                       
end

%% Serial Port connecting
if p.EEG == 1
    SerialPort = BioSemiSerialPort();
end

%%
p.s = round(sum(100*clock));
rand('state', p.s);

%%
ListenChar(2);

% build an output file name and check to make sure that it does not exist already
p.root = pwd;
if ~exist([p.root, '/data/'], 'dir')
    mkdir([p.root, '/data/']);
end

mkdir([p.root, '/data/s', num2str(p.subNum)]);

%% set up screen - load the CLUT to get the correct gamma value, open a
% screen that is filled with grey

AssertOpenGL;
% Open onscreen window:
Screen('Preference', 'SkipSyncTests', 0);
% window characteristics:

screen = max(Screen('Screens'));
if mini_screen == 1 
    [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1921/2, 1081/2])); % hard code debugging
else
    [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1921, 1081])); % hard code debugging
end

[winWidth, winHeight] = Screen('WindowSize', win);

priorityLevel = MaxPriority(win);
Priority(priorityLevel);
flipT = Screen('GetFlipInterval', win);  

black = 0;
white = 255;
red = [255 0 0];
blue = [0 0 255];
rd = 255;
bl = 255;
background = 128; % background color
p.xcenter = winWidth/2; % center is at the upper right corner
p.ycenter = winHeight/2;
% Fill screen with background color:
Screen('FillRect', win, background);
% Initial display and sync to timestamp:
[VBLTimestamp] = Screen(win, 'Flip');

Screen('BlendFunction', win, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);



%% load sound
% 
% freq_sound = 2000;      % 2000 Hz for open
% dur_ms_sound = 200;    % ms
% fs_sound = 44100;      % sample rate
% t_sound = 0:1/fs_sound:(dur_ms_sound/1000 - 1/fs_sound);
% y_sound = 0.3*sin(2*pi*freq_sound*t_sound);   % 0.3 = volume
% 
% [soud_thai_hunger, s_th_1] = audioread(strcat(p.root, '/sound/thai_sound_hunger.mp3')); 
% [soud_thai_stress, s_th_2] = audioread(strcat(p.root, '/sound/thai_sound_stress.mp3')); 
% [soud_thai_arousal, s_th_3] = audioread(strcat(p.root, '/sound/thai_sound_arousal.mp3'));
% [soud_thai_mood, s_th_4] = audioread(strcat(p.root, '/sound/thai_sound_mood.mp3')); 




%% set letter details

if mini_screen == 1 
    Font = 'Arial'; Screen('TextSize', win, 30/2);
else
    Font = 'Arial'; Screen('TextSize', win, 30);
end


Screen('TextFont', win, Font);
Screen('TextColor', win, black);
HideCursor;

%% stimulus parameters
% position of target and checkerboard
p.Rec_stim = 390; % stim distance from the fixation in pixel
p.Rec_cue = 100; % cue distanceq from the fixation in pixel
p.Rfix = 5; % radius of fixation
p.Rstim = 70; % stim width of the stimulus
p.Rcue = 75;
p.Rring = 140;

% key setting
KbName('UnifyKeyNames');

% responses codes
numCode =  [KbName('w') KbName('e') KbName('r') KbName('t') ... % -4 -3 -2 -1
            KbName('space') ...                                 % 0
            KbName('u') KbName('i') KbName('o') KbName('p') ];  % 1 2 3 4 
        
numCodex = [KbName('w') KbName('e') KbName('r') KbName('t') ...
            KbName('space') ...
            KbName('u') KbName('i') KbName('o') KbName('p') ]; % responses codes

abortKey = KbName('ESCAPE');


CategorizeCode = [KbName('u'),KbName('t')];

AppealCode =   [KbName('w') KbName('e') KbName('r') KbName('t') ...
                KbName('space') ...
                KbName('u') KbName('i') KbName('o') KbName('p') ];

FlushEvents;



% x-y position for search array
deg_loc = 0:2*pi/12:2*pi-pi/12;
p.LocX = p.xcenter+p.Rec_stim*(cos(deg_loc)); % stim
p.LocY = p.ycenter+p.Rec_stim*(sin(deg_loc));
p.LocXc = p.xcenter+p.Rec_cue*(cos(deg_loc)); % cue
p.LocYc = p.ycenter+p.Rec_cue*(sin(deg_loc));





%% set pic
texSize = 500;
% 
% folder_sub = sprintf('s%d', p.subNum);



data_load = load(fullfile('data',['s',num2str(p.subNum)],['sbj',num2str(p.subNum),'_day',num2str(p.dayNum),'_session' ,num2str(p.session_num),'_label.mat']), 'p','b','s');

p.data_load.p = data_load.p;
p.data_load.b = data_load.b;
p.data_load.s = data_load.s;


% p.list_food_appeal_name_img 

p.list_day_1_image_type_food_nonfood = data_load.b.image_type_food_nonfood_ntg{p.runNum};
p.list_day_1_img_score = data_load.b.score_img_use{p.runNum};
p.list_day_1_b.appeal_type_postive_neutral = data_load.b.appeal_type_postive_neutral_ntg{p.runNum};

%% creat texture

floder_img = 'test_6_data_base';

p.order_show_pic = data_load.b.name_img_use{p.runNum};


tex_img = [];

disp(p.order_show_pic)
for i = 1:numel(p.order_show_pic)
    
    fname = sprintf('image_use_%03d.png', p.order_show_pic(i));   % image_use_123.png'
    fpath = fullfile(floder_img, fname);
    img = imread(fpath);
    tex_img(i) = Screen('MakeTexture', win, img);
    
end


%% set block
p.time_show_pic = 500/1000;
p.categorize_atten_dur = 2;
p.appealing_atten_dur = 2;

set_time_delay_flip = 1;
set_time_delay_flip_loop = 1;
set_time_wait = 10 ;

set_time_rating = 0;
kb_key = 0; % key protect hold key
key_was_pressed = 0;

%% Inter-trial interval duration
iti_1 = 800/1000 ;
iti_2 = 1200/1000 ;
n_iti = numel(p.order_show_pic);
iti = linspace(iti_1,iti_2, n_iti);
p.iti_shuf = Shuffle(iti);

%% set trial
num_order = numel(p.order_show_pic);


categorize_rate = nan(1,num_order);

answer_order_name_food_correct =  nan(1,num_order);
answer_order_name_non_food_correct =  nan(1,num_order);

answer_appeal_rate_food = nan(1,num_order);
answer_appeal_rate_non_food = nan(1,num_order);

p.rate_categorize_atten_dur_real   =  nan(1,num_order);
p.rate_categorize_atten_onset      =  nan(1,num_order);
p.rate_categorize_atten_RT         =  nan(1,num_order);
p.rate_categorize_atten_resp       =  nan(1,num_order);

p.rate_appealing_atten_dur_real   =  nan(1,num_order);
p.rate_appealing_atten_onset      =  nan(1,num_order);
p.rate_appealing_atten_RT         =  nan(1,num_order);
p.rate_appealing_atten_resp       =  nan(1,num_order);


%% Starting
time_use = [0 0];


DrawFormattedText(win, 'Are you ready?', 'center', p.ycenter-200 , black);
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');

KbWait;
trigger_send = 251 ;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end
time_use(1) = GetSecs();
%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));

%% wait 10s
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, ' Wait ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');

 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_wait+jit(1));
%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));

%% 1st rating Hunger Stress Arousal Mood
if skip_self_rating == 0

p.rate1dur = set_time_rating;
% p.rate1stimdur = 4;
p.rate1resp = nan(1, 4);
p.rate1RT= nan(1, 4);

rating1_code{1} = [241,242,243,244] ;

kb_key = 0; % key protect hold key
 
key_was_pressed = 0;
 
for t = 1:4
    p.rate1dur_real(t) = 0;
%     key_was_pressed = 0;

 
    if t ==1
%         sound(soud_thai_hunger, s_th_1);
        DrawFormattedText(win, 'Hunger Rating', 'center', p.ycenter-200, black);
%         DrawFormattedText(win, 'ให้คะแนนระดับ ความหิว', 'center', p.ycenter-250, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely full                                                     Extremely hungry', 'center', p.ycenter+50, black);
    elseif t ==2 
%         sound(soud_thai_stress, s_th_2);
        DrawFormattedText(win, 'Stress Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely relaxed                                            Extremely stressed', 'center', p.ycenter+50, black); 
    elseif t ==3
%         sound(soud_thai_arousal, s_th_3);
        DrawFormattedText(win, 'Arousal Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely sleepy                                                Extremely alert', 'center', p.ycenter+50, black); 
    elseif t ==4 
%         sound(soud_thai_mood, s_th_4);
        DrawFormattedText(win, 'Mood Rating', 'center', p.ycenter-200, black);
        DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely negative                                           Extremely positive', 'center', p.ycenter+50, black); 
    end
    
 
    DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter-50, black);
    
    [VBLTimestamp] = Screen(win, 'Flip');
  
    
    if p.rate1dur_real(t) == 0 
 
        if p.EEG == 1
              SerialPort.sendTrigger(rating1_code{1}(t)); % sit
              disp("SerialPort.sendTrigger : "+num2str(rating1_code{1}(t)));
        else 
            disp("SerialPort.sendTrigger : "+num2str(rating1_code{1}(t)));
              
        end
        p.rate1onset(t) = VBLTimestamp;
    end
    
    
    key_loop_wait_next = 1; % key loop for wait rating
    
%     kb_key = 0; % key protect hold key
 
    while key_loop_wait_next == 1 %loop wait rating

        if key_was_pressed == 0 

            [key_was_pressed, press_time, key_list] = KbCheck; % check responses
    
            if key_was_pressed

                key_code = find(key_list);
 
                if key_code == abortKey % abort key
                    ListenChar(0);
                    ShowCursor;
                    clear screen;
                    Screen('CloseAll')
                    break; 
                    
                elseif ismember(key_code(1), numCode) %rating
                    if kb_key == 0 % for protect hold key
                        
                        kb_key = 1; %on protect hold key
                        clear respindex
                        respindex = find(numCode == key_code(1))-5;
                        p.rate1RT(t) = press_time-p.rate1onset(t);
                        p.rate1resp(t) = respindex ;
                        
                        key_loop_wait_next = 0; % exit loop to go next rating
                    end
                end
                key_was_pressed = 0; % reset for repeat when press wrong button
            
            else
                key_was_pressed = 0;
                kb_key = 0; % off protect hold when release
                
            end
        end

        
        p.rate1dur_real(t) = GetSecs() - p.rate1onset(t);
    end
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    Screen(win, 'Flip');
    WaitSecs(set_time_delay_flip);
 
end
end
%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));
%% wait  ready
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, 'Ready ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');

 jit = Shuffle(0:0.01:0.1);
WaitSecs(3+jit(1));

%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));

for t = 1:numel(p.order_show_pic)
    

%   
% %% wait dot
%     Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
%     Screen(win, 'Flip');
%     jit = Shuffle(0:0.01:0.1);
%     WaitSecs(set_time_delay_flip_loop+jit(1));
    
%% 1st jit



    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
   
    y_line_1 = 325 ;
    y_line_2 = y_line_1 + 75 ;
    y_line_3 = y_line_2 + 75 ;
    DrawFormattedText(win, 'Appeal rating', 'center', p.ycenter+y_line_1, black);
    DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter+y_line_2, black);
    DrawFormattedText(win, 'Neutral', 'center', p.ycenter+y_line_3, black); 
    DrawFormattedText(win, 'Extremely unappealing                                           Extremely appealing', 'center', p.ycenter+y_line_3, black); 
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    
    Screen(win, 'Flip');
    check_t.time_start_iti(t) = GetSecs();

    WaitSecs(p.iti_shuf(t));

    
    
%% appeal rating
        disp("===============================================================================");
        disp("Show picture order : "+num2str(t));
        trigger_send = t ;
        disp("SerialPort.sendTrigger : "+num2str(trigger_send));
        if p.EEG == 1
            SerialPort.sendTrigger(trigger_send);
        end
        destRect = CenterRectOnPoint([0 0 texSize texSize], p.xcenter, p.ycenter);
        Screen('DrawTexture', win, tex_img(t), [], destRect);
    
    
        p.rate_appealing_atten_dur_real(t) = 0;

        y_line_1 = 325 ;
        y_line_2 = y_line_1 + 75 ;
        y_line_3 = y_line_2 + 75 ;
        DrawFormattedText(win, 'Appeal rating', 'center', p.ycenter+y_line_1, black);
        DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter+y_line_2, black);

        DrawFormattedText(win, 'Neutral', 'center', p.ycenter+y_line_3, black); 
        DrawFormattedText(win, 'Extremely unappealing                                           Extremely appealing', 'center', p.ycenter+y_line_3, black); 
        Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
        [VBLTimestamp] = Screen(win, 'Flip');
        check_t.time_end_iti(t) = GetSecs();
        check_t.time_iti_use(t) = check_t.time_end_iti(t)  - check_t.time_start_iti(t);
        check_t.time_start_pic(t) = GetSecs();
    
        if p.rate_appealing_atten_dur_real(t) == 0 
            p.rate_appealing_atten_onset(t) = VBLTimestamp;
        end

        %key_loop_wait_next = 1; % key loop for wait rating
        check_dur = 0;
        responded = 0;
        while check_dur < p.appealing_atten_dur %loop wait rating
    %         disp("while loop")
            if responded == 0
                if key_was_pressed == 0 
        %             disp("if 1")
                    [key_was_pressed, press_time, key_list] = KbCheck; % check responses

                    if key_was_pressed
        %                 disp("if 2")
                        key_code = find(key_list);

                        if key_code == abortKey % abort key
                            ListenChar(0);
                            ShowCursor;
                            clear screen;
                            Screen('CloseAll')
                            break; 

                        elseif ismember(key_code, AppealCode)

                            if kb_key == 0 % for protect hold key

                                kb_key = 1; %on protect hold key
                                clear respindex
                                respindex = find(numCode == key_code(1))-5;
                                p.rate_appealing_atten_RT(t) = press_time-p.rate_appealing_atten_onset(t);
                                p.rate_appealing_atten_resp(t) = respindex ;
                                disp("------------");
                                disp("Anwser Apealling pic " + t + " : "+num2str(respindex));
                                
                                if respindex == -4
                                    trigger_send =  224;
                                elseif respindex == -3
                                    trigger_send =  223;
                                elseif respindex == -2
                                    trigger_send =  222;
                                elseif respindex == -1
                                    trigger_send =  221;
                                elseif respindex == 0
                                    trigger_send =  210;
                                elseif respindex == 1
                                    trigger_send =  211;
                                elseif respindex == 2
                                    trigger_send =  212;
                                elseif respindex == 3
                                    trigger_send =  213;
                                elseif respindex == 4
                                    trigger_send =  214;
                                end

                                
                                disp("SerialPort.sendTrigger : "+num2str(trigger_send));
                                if p.EEG == 1
                                    SerialPort.sendTrigger(trigger_send);
                                end
                                %key_loop_wait_next = 0; % exit loop to go next rating\
                                p.rate_appealing_atten_dur_real(t) = GetSecs() - p.rate_appealing_atten_onset(t);
                                responded = 1;
                            end
                        end
                        key_was_pressed = 0; % reset for repeat when press wrong button

                    else
                        key_was_pressed = 0;
                        kb_key = 0; % off protect hold when release
                    end
                end
            end
            check_dur = GetSecs() - p.rate_appealing_atten_onset(t);
        end
        Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
        Screen(win, 'Flip');
        check_t.time_end_pic(t) = GetSecs();
        check_t.time_pic_use(t) = check_t.time_end_pic(t)  - check_t.time_start_pic(t);
%         
% %% wait dot
%     Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
%     Screen(win, 'Flip');
%     jit = Shuffle(0:0.01:0.1);
%     WaitSecs(set_time_delay_flip_loop+jit(1));


end

%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));

%% 2nd rating Hunger Stress Arousal Mood
if skip_self_rating == 0 
p.rate2dur = set_time_rating;
% p.rate2stimdur = 4;
p.rate2resp = nan(1, 4);
p.rate2RT= nan(1, 4);

rating2_code{1} = [246,247,248,249] ;

kb_key = 0; % key protect hold key
 
key_was_pressed = 0;
 
for t = 1:4
    p.rate2dur_real(t) = 0;
%     key_was_pressed = 0;

 
    if t ==1
        DrawFormattedText(win, 'Hunger Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely full                                                     Extremely hungry', 'center', p.ycenter+50, black);
    elseif t ==2 
        DrawFormattedText(win, 'Stress Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely relaxed                                            Extremely stressed', 'center', p.ycenter+50, black); 
    elseif t ==3
        DrawFormattedText(win, 'Arousal Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely sleepy                                                Extremely alert', 'center', p.ycenter+50, black); 
    elseif t ==4 
        DrawFormattedText(win, 'Mood Rating', 'center', p.ycenter-200, black);
        DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely negative                                           Extremely positive', 'center', p.ycenter+50, black); 
    end
    
 
    DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter-50, black);
    
    [VBLTimestamp] = Screen(win, 'Flip');
  
    
    if p.rate2dur_real(t) == 0 
 
        if p.EEG == 1
              SerialPort.sendTrigger(rating2_code{1}(t)); % sit
              disp("SerialPort.sendTrigger : "+num2str(rating2_code{1}(t)));
        else 
            disp("SerialPort.sendTrigger : "+num2str(rating2_code{1}(t)));
              
        end
        p.rate2onset(t) = VBLTimestamp;
    end
    
    
    key_loop_wait_next = 1; % key loop for wait rating
    
%     kb_key = 0; % key protect hold key
 
    while key_loop_wait_next == 1 %loop wait rating

        if key_was_pressed == 0 

            [key_was_pressed, press_time, key_list] = KbCheck; % check responses
    
            if key_was_pressed

                key_code = find(key_list);
 
                if key_code == abortKey % abort key
                    ListenChar(0);
                    ShowCursor;
                    clear screen;
                    Screen('CloseAll')
                    break; 
                    
                elseif ismember(key_code(1), numCode) %rating
                    if kb_key == 0 % for protect hold key
                        
                        kb_key = 1; %on protect hold key
                        clear respindex
                        respindex = find(numCode == key_code(1))-5;
                        p.rate2RT(t) = press_time-p.rate2onset(t);
                        p.rate2resp(t) = respindex ;
                        
                        key_loop_wait_next = 0; % exit loop to go next rating
                    end
                end
                key_was_pressed = 0; % reset for repeat when press wrong button
            
            else
                key_was_pressed = 0;
                kb_key = 0; % off protect hold when release
                
            end
        end

        
        p.rate2dur_real(t) = GetSecs() - p.rate2onset(t);
    end
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    Screen(win, 'Flip');
    WaitSecs(set_time_delay_flip);
 
end
end
%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));

%% wait 10s
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, ' Wait ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');

 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_wait+jit(1));

%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));

trigger_send = 252 ;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end

time_use(2) = GetSecs();
disp('-----------------------------------------------------------');
time_use(2) = GetSecs();
disp("time use per block :"+num2str(time_use(2)-time_use(1)));
disp('-----------------------------------------------------------');

%% save

p.check_t = check_t;
fName = [p.root, '/data/s', num2str(p.subNum), '/food_apealing_atten' '_sbj',  num2str(p.subNum), '_day', num2str(p.dayNum),'_session', num2str(p.session_num),  '_block', num2str(p.runNum) '.mat'];

save(fName, 'p');
ShowCursor;
ListenChar(0);
Screen('CloseAll');
close all;

% block_time = (GetSecs - block_start)/60;

% mean(p.hit)
% nanmean(p.RT)
% end
% end