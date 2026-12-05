% Clear all variables and close all figures
clear all;
close all;
clc;

% Load energy consumption data
data = readtable('martian_year_total_energy_consumption.csv');

% Extract the energy consumption column and normalize
energy_consumption = data.Total_Energy_Consumption_kWh;
min_consumption = min(energy_consumption);
max_consumption = max(energy_consumption);
energy_consumption_norm = (energy_consumption - min_consumption) / (max_consumption - min_consumption);

% Define sequence length (past 24 hours)
sequence_length = 24;

% Prepare sequences for LSTM input
X = zeros(length(energy_consumption_norm) - sequence_length, sequence_length);
Y = zeros(length(energy_consumption_norm) - sequence_length, 1);

for i = 1:length(energy_consumption_norm) - sequence_length
    X(i, :) = energy_consumption_norm(i:i+sequence_length-1);
    Y(i) = energy_consumption_norm(i + sequence_length);
end

% Remove any rows with NaN values
valid_rows = ~any(isnan(X), 2) & ~isnan(Y);
X = X(valid_rows, :);
Y = Y(valid_rows);

% Split into training and testing sets (80% train, 20% test)
train_size = round(0.8 * size(X, 1));
XTrain = X(1:train_size, :);
YTrain = Y(1:train_size);
XTest = X(train_size+1:end, :);
YTest = Y(train_size+1:end);

% Convert XTrain and XTest to cell arrays
XTrain = num2cell(XTrain, 2); % Each cell contains a [1 x sequence_length] vector
XTest = num2cell(XTest, 2);

% Define LSTM network architecture
layers = [
    sequenceInputLayer(1)
    lstmLayer(50, 'OutputMode', 'last')
    fullyConnectedLayer(1)
    regressionLayer
];

% Training options
options = trainingOptions('adam', ...
    'MaxEpochs', 20, ...
    'MiniBatchSize', 64, ...
    'Shuffle', 'every-epoch', ...
    'ValidationData', {XTest, YTest}, ...
    'ValidationFrequency', 30, ...
    'Verbose', 1, ...
    'Plots', 'training-progress');

% Train the network
net = trainNetwork(XTrain, YTrain, layers, options);

% Reverse normalization function
reverseNorm = @(data) data * (max_consumption - min_consumption) + min_consumption;

% Seasons ranges (assuming the data covers one Martian year)
% Adjust the ranges as per your dataset if needed
spring_range = 1:194*24;
summer_range = (194*24+1):(194+178)*24;
autumn_range = ((194+178)*24+1):(194+178+142)*24;
winter_range = ((194+178+142)*24+1):length(energy_consumption_norm);

% Prepare figure
figure('Units', 'normalized', 'Position', [0, 0, 1, 0.8]);

% Plot energy consumption for each season

% Plot Spring Energy Consumption
spring_start = spring_range(1);
plotSingleSol(energy_consumption_norm, spring_start, 1, 'Spring Energy Consumption', reverseNorm);

% Plot Summer Energy Consumption
summer_start = summer_range(1);
plotSingleSol(energy_consumption_norm, summer_start, 2, 'Summer Energy Consumption', reverseNorm);

% Plot Autumn Energy Consumption
autumn_start = autumn_range(1);
plotSingleSol(energy_consumption_norm, autumn_start, 3, 'Autumn Energy Consumption', reverseNorm);

% Plot Winter Energy Consumption
winter_start = winter_range(1);
plotSingleSol(energy_consumption_norm, winter_start, 4, 'Winter Energy Consumption', reverseNorm);

% Plot Energy Consumption during a Dust Storm
% Assuming a 'Dust_Storm' column exists in your data to identify dust storm periods
if ismember('Dust_Storm', data.Properties.VariableNames)
    dust_storm_start = find(data.Dust_Storm == 1, 1); % Find the first occurrence of a dust storm
else
    % If there's no 'Dust_Storm' column, use a default index
    dust_storm_start = length(energy_consumption_norm) - 2*24; % Last 2 days
end

plotSingleSol(energy_consumption_norm, dust_storm_start, 5, 'Dust Storm Energy Consumption', reverseNorm);

% Adjust subplot layouts
subplot(2, 3, 6);
axis off; % Empty subplot

% Add overall title
sgtitle('Energy Consumption Over a Single Sol for Different Conditions');

%% Function definitions

function plotSingleSol(data_norm, range_start, subplot_position, title_text, reverseNorm)
    % Extract one sol of data
    sol_hours = 24; % Martian sol is approximately 24.6 hours, but we'll use 24 for plotting
    num_points = sol_hours;
    % Ensure we don't exceed data length
    if range_start + num_points - 1 > length(data_norm)
        num_points = length(data_norm) - range_start + 1;
    end
    data_sol = data_norm(range_start : range_start + num_points - 1);
    % Generate x-axis in hours
    x_hours = 1:num_points;
    % Plot
    subplot(2, 3, subplot_position);
    plot(x_hours, reverseNorm(data_sol), 'r', 'LineWidth', 1.5);
    title(title_text);
    xlabel('Hour');
    ylabel('Energy Consumption (kWh)');
    grid on;
    xlim([1, num_points]);
    xticks(0:4:num_points);
end
