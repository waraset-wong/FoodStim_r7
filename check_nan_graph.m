clear;

sbj = 73;
data_folder = sprintf('Z:\\EEG\\Food_stim_r7\\data\\s%d', sbj);

days = [2 3];      % เลือกวัน: [2] หรือ [3] หรือ [2 3]
sessions = 1:4;
blocks = 1:4;

varname = 'rate_appealing_atten_resp';

nDay = numel(days);

figure('Color','w');

for d = 1:nDay

    day = days(d);

    hitCount = [];
    missCount = [];
    labels = {};

    for sess = sessions
        for block = blocks

            fname = dir(fullfile(data_folder, ...
                sprintf('food_apealing_atten_sbj%d_day%d_session%d_block%d*.mat', ...
                sbj, day, sess, block)));

            if isempty(fname)
                hit = 0;
                miss = 0;
            else
                S = load(fullfile(fname(1).folder, fname(1).name));

                x = S.p.(varname);

                miss = sum(isnan(x(:)));
                hit  = sum(~isnan(x(:)));
            end

            hitCount(end+1) = hit;
            missCount(end+1) = miss;

            labels{end+1} = sprintf('B%d', block);

        end
    end

    subplot(1, nDay, d);

    Y = [hitCount(:), missCount(:)];

    b = bar(Y, 'grouped');
    hold on;

    % legend เฉพาะแท่ง 2 แบบ
    lgd = legend(b, {'On-time response', 'Miss / NaN'}, ...
        'Location', 'northoutside', ...
        'Orientation', 'horizontal', ...
        'Box', 'off');
    lgd.AutoUpdate = 'off';

    title(sprintf('Day %d', day), 'FontWeight','bold');
    ylabel('Count');

    xticks(1:numel(labels));
    xticklabels(labels);
    xtickangle(0);

    ylim([0 max(Y(:))*1.25]);

    grid on;
    box off;

    % ตัวเลขบนแท่ง
    for k = 1:numel(b)

        xEnd = b(k).XEndPoints;
        yEnd = b(k).YEndPoints;

        text(xEnd, yEnd, string(Y(:,k)), ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'bottom', ...
            'FontSize', 8, ...
            'HandleVisibility','off');
    end

    % เส้นแบ่ง session
    h1 = xline(4.5, 'k--');
    h2 = xline(8.5, 'k--');
    h3 = xline(12.5, 'k--');

    set([h1 h2 h3], 'HandleVisibility','off');

    % ชื่อ session ด้านล่าง
    yl = ylim;

    text(2.5,  -yl(2)*0.12, 'Session 1', ...
        'HorizontalAlignment','center', ...
        'FontSize', 9, ...
        'HandleVisibility','off');

    text(6.5,  -yl(2)*0.12, 'Session 2', ...
        'HorizontalAlignment','center', ...
        'FontSize', 9, ...
        'HandleVisibility','off');

    text(10.5, -yl(2)*0.12, 'Session 3', ...
        'HorizontalAlignment','center', ...
        'FontSize', 9, ...
        'HandleVisibility','off');

    text(14.5, -yl(2)*0.12, 'Session 4', ...
        'HorizontalAlignment','center', ...
        'FontSize', 9, ...
        'HandleVisibility','off');

    % กัน label ด้านล่างโดนตัด
    ax = gca;
    ax.Position(2) = ax.Position(2) + 0.06;
    ax.Position(4) = ax.Position(4) - 0.06;

end

sgtitle(sprintf('Subject %d: On-time response vs Miss / NaN', sbj));