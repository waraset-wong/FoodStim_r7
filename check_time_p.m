close all;
clear ;
sub     = 43;
day     = 3;   % 2 หรือ 3
session = 1;   % 1-4
block   = 1;   % 1-4

filename = sprintf( ...
    'Z:\\EEG\\Food_stim_r7\\data\\s%d\\food_apealing_atten_sbj%d_day%d_session%d_block%d.mat', ...
    sub, sub, day, session, block);

load(filename);
% แปลงเป็น ms
time_pic_ms = p.check_t.time_pic_use * 1000;

time_pic_ideal = ones(1,50)*2* 1000;


time_iti_ms = p.check_t.time_iti_use * 1000;

time_rt_ms = p.rate_appealing_atten_RT * 1000;

time_iti_ideal = p.iti_shuf* 1000;

figure;

%% ITI
subplot(3,1,1)
hold on;
plot(time_iti_ms,'-or','LineWidth',1.5,'MarkerSize',5);
plot(time_iti_ideal,'--xg','LineWidth',1.5,'MarkerSize',5);
ylim([500 1500]);
xlim([0.5 50.5]);
xlabel('Trial');
ylabel('Time (ms)');
title('ITI');
grid on;
legend('real','ideal')
%% Picture onset
subplot(3,1,2)
hold on;
plot(time_pic_ms,'-ob','LineWidth',1.5,'MarkerSize',5);
plot(time_pic_ideal,'--xm','LineWidth',1.5,'MarkerSize',5);

ylim([1900 2100]);
xlim([0.5 50.5]);
xlabel('Trial');
ylabel('Time (ms)');
title('Picture onset');
grid on;
legend('real','ideal')
%% Reaction time by trial
subplot(3,1,3)

trial_num = 1:numel(time_rt_ms);

bar(trial_num, time_rt_ms, 1);
ylim([0 3000]);
xlim([0.5 50.5]);
xlabel('Trial');
ylabel('Time (ms)');
title('RT');

grid on;
box on;



sgtitle(sprintf('Subject %d\nDay %d  |  Session %d  |  Block %d', ...
    sub, day, session, block), ...
    'FontSize',16,'FontWeight','bold');