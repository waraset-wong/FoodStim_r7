    
clear all;
close all;
%% fast and auto run

%% get subject info
prompt = {'Subject','Day','Fasting','Close eye first','Session', 'Block',  'Sex', 'Hand', 'Age', 'deadline(0.2-2; start 0.6)', 'EEG or not'};

% fill in some stock answers to the gui inputeee
% boxes
% 1 session 6 blocks
defAns = {
    '35'              ...   # 'Subject'
    ,'2'              ...   # 'Day' day 2 day3
    ,'1'              ...   # 1 'Fasting' or  0 'No Fasting' 
    ,'1'              ...   # 1 'Close eye first' or 0 'Open eye first'
    ,'1'              ...   # 'Session' 1 session
    ,'2'              ...   # 'Block'  block 1 for before main task   block 2 for after main task 
    ,'f'              ...   # 'Sex'
    ,'r'              ...   # 'Hand'
    ,'22'             ...   # 'Age'
    ,'.6'             ...   # 'deadline(0.2-2; start 0.6)'
    ,'1'              ...   # 'EEG or not'
    }; 
mini_screen = 0; % 0 for full screen , 1 for 1/4 screen paralle watch command window
skip_self_rating = 0; % 0 for run in real experiment , 1 skip self rating for faster check
time_close_open_eye = 150 ; % [ defualt 150 ] time for close eye 1 trials 1 block have 2 trials

box = inputdlg(prompt,'Enter Subject Information...', 1, defAns);
if length(box)==length(defAns) % simple check for enough input, otherw ise bail out
    p.subNum=str2double(box{1});
    p.dayNum = str2double(box{2});
    p.fasting_yes_no = str2double(box{3});
    p.close_eye_first = str2double(box{4});
    p.session_num = str2double(box{5});
    p.runNum=str2double(box{6});
    p.sex = box{7}; 
    p.hand = box{8};
    p.age = str2double(box{9});
    p.rspdeadline = str2double(box{10}); 
    p.EEG = str2double(box{11});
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

% [win, scr_rect] = Screen('OpenWindow', 0);
[win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1921, 1081])); % hard code debugging
% [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1921/2, 1081/2])); % hard code debugging
% [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1441, 901])); % nin's mac full screen
[winWidth, winHeight] = Screen('WindowSize', win);

priorityLevel = MaxPriority(win);
Priority(priorityLevel);
flipT = Screen('GetFlipInterval', win);  

black = 0;
white = 255;
red = [255 0 0];
blue = [0 0 255];
green = [0 255 0];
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



%% set letter details
Font = 'Arial'; Screen('TextSize', win, 30);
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

% responses codes
KbName('UnifyKeyNames');

numCode =  [KbName('w') KbName('e') KbName('r') KbName('t') ... % -4 -3 -2 -1
            KbName('space') ...                                 % 0
            KbName('u') KbName('i') KbName('o') KbName('p') ];  % 1 2 3 4 
        
numCodex = [KbName('w') KbName('e') KbName('r') KbName('t') ...
            KbName('space') ...
            KbName('u') KbName('i') KbName('o') KbName('p') ]; % responses codes

abortKey = KbName('ESCAPE');

answer_key = [KbName('u') ...
            KbName('t') ...
            KbName('space') ]; % responses codes
FlushEvents;

% x-y position for search array
deg_loc = 0:2*pi/12:2*pi-pi/12;
p.LocX = p.xcenter+p.Rec_stim*(cos(deg_loc)); % stim
p.LocY = p.ycenter+p.Rec_stim*(sin(deg_loc));
p.LocXc = p.xcenter+p.Rec_cue*(cos(deg_loc)); % cue
p.LocYc = p.ycenter+p.Rec_cue*(sin(deg_loc));

%% set time close open eye
p.time_close_open_eye = time_close_open_eye;
%% set time 
set_time_delay_flip = 1;
set_time_wait = 10;

%% Starting
time_use = [0 0];

DrawFormattedText(win, 'Are you ready?', 'center', p.ycenter-200 , black);
% DrawFormattedText(win,'Food mask'  , 'center', p.ycenter-100, black);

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
WaitSecs(2+jit(1));
%% self rating 1 at start
%% 1st rating Hunger Stress Arousal Mood

set_time_rating = 0;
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


%% close open eye 1
if mod(p.close_eye_first,2) == 1
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, 'Close eye ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');
freq = 500;      % 500 Hz for close || 2000 Hz for open
dur_ms = 100;    % ms
fs = 44100;      % sample rate
t = 0:1/fs:(dur_ms/1000 - 1/fs);
y = 0.8*sin(2*pi*freq*t);   % 0.3 = volume
sound(y, fs);

trigger_send = 151 ;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end
 jit = Shuffle(0:0.01:0.1);
WaitSecs(p.time_close_open_eye+jit(1));

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, 'Open eye ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');
freq = 2000;      % 500 Hz for close || 2000 Hz for open
dur_ms = 100;    % ms
fs = 44100;      % sample rate
t = 0:1/fs:(dur_ms/1000 - 1/fs);
y = 0.8*sin(2*pi*freq*t);   % 0.3 = volume
sound(y, fs);
trigger_send = 152 ;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end
 jit = Shuffle(0:0.01:0.1);
WaitSecs(p.time_close_open_eye+jit(1));


elseif mod(p.close_eye_first,2) == 0
        Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, 'Open eye ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');

freq = 2000;      % 500 Hz for close || 2000 Hz for open
dur_ms = 100;    % ms
fs = 44100;      % sample rate
t = 0:1/fs:(dur_ms/1000 - 1/fs);
y = 0.8*sin(2*pi*freq*t);   % 0.3 = volume
sound(y, fs);

trigger_send = 152 ;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end
 jit = Shuffle(0:0.01:0.1);
WaitSecs(p.time_close_open_eye+jit(1));

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
DrawFormattedText(win, 'Close eye ', 'center', p.ycenter-200, black);
[VBLTimestamp] = Screen(win, 'Flip');

freq = 500;      % 500 Hz for close || 2000 Hz for open
dur_ms = 100;    % ms
fs = 44100;      % sample rate
t = 0:1/fs:(dur_ms/1000 - 1/fs);
y = 0.8*sin(2*pi*freq*t);   % 0.3 = volume
sound(y, fs);

trigger_send = 151;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end
 jit = Shuffle(0:0.01:0.1);
WaitSecs(p.time_close_open_eye+jit(1));

end
freq = 2000;      % 500 Hz for close || 2000 Hz for open
dur_ms = 100;    % ms
fs = 44100;      % sample rate
t = 0:1/fs:(dur_ms/1000 - 1/fs);
y = 0.8*sin(2*pi*freq*t);   % 0.3 = volume
sound(y, fs);

%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(set_time_delay_flip+jit(1));
%% self rating 2 at start
%% 2nd rating Hunger Stress Arousal Mood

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
%% end 
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');

trigger_send = 252 ;
disp("SerialPort.sendTrigger : "+num2str(trigger_send));
if p.EEG == 1
    SerialPort.sendTrigger(trigger_send);
end

WaitSecs(1);

% %% wait  dot 
% Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
% 
% [VBLTimestamp] = Screen(win, 'Flip');
% 
%  jit = Shuffle(0:0.01:0.1);
% WaitSecs(2+jit(1));


%% save trial data from this block
% p.subNum
% p.subNum
% p.session_num
% p.runNum

fName = [p.root, '/data/s', num2str(p.subNum), '/close_open_eye' '_sbj',  num2str(p.subNum), '_day', num2str(p.dayNum), '_session', num2str(p.session_num),  '_block', num2str(p.runNum) '.mat'];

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