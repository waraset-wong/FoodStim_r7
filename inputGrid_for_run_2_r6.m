function data = inputGrid_for_run_2_r6()

fig = uifigure('Name','Input Grid','Position',[300 200 500 600]);

grid = uigridlayout(fig,[11 3]);
grid.RowHeight = [{40}, repmat({45},1,9), {50}];
grid.ColumnWidth = {80,180,180};

ratings = -4:4;
fields = cell(9,2);

uilabel(grid,'Text','Rating','HorizontalAlignment','center');
uilabel(grid,'Text','Neutral','HorizontalAlignment','center');
uilabel(grid,'Text','Positive','HorizontalAlignment','center');

for r = 1:9
    uilabel(grid,'Text',num2str(ratings(r)), ...
        'HorizontalAlignment','center');

    for c = 1:2
        fields{r,c} = uieditfield(grid,'text', ...
            'Value','0');   % ช่องว่าง
    end
end

btn = uibutton(grid,'Text','Submit');
btn.Layout.Row = 11;
btn.Layout.Column = [1 3];
btn.ButtonPushedFcn = @submitCallback;

data = [];

uiwait(fig);

    function submitCallback(~,~)

        data = zeros(9,2);

        for r = 1:9
            for c = 1:2

                txt = strtrim(fields{r,c}.Value);

                if isempty(txt)
                    uialert(fig,'กรอกให้ครบทุกช่องก่อนกด Submit','Error');
                    return
                end

                val = str2double(txt);

                if isnan(val)
                    uialert(fig,'กรอกได้เฉพาะตัวเลขเท่านั้น','Error');
                    return
                end

                if val < 0
                    uialert(fig,'จำนวนภาพห้ามติดลบ','Error');
                    return
                end
                

                
                if mod(val,1) ~= 0
                    uialert(fig,'จำนวนภาพต้องเป็นจำนวนเต็ม','Error');
                    return
                end

                data(r,c) = val;
            end
        end
% ===== เช็คผลรวมแต่ละ column =====
        sumNeutral = sum(data(:,1));
        sumPositive = sum(data(:,2));

        if sumNeutral ~= 100
            uialert(fig,'ผลรวม Neutral ต้องเท่ากับ 100','Error');
            return
        end

        if sumPositive ~= 100
            uialert(fig,'ผลรวม Positive ต้องเท่ากับ 100','Error');
            return
        end
        resultTable = table(ratings', data(:,1), data(:,2), ...
            'VariableNames', {'Rating','Neutral','Positive'});

        disp(resultTable)

        assignin('base','inputGridData',data);
        assignin('base','inputGridTable',resultTable);

        uiresume(fig);
        close(fig);
    end

end