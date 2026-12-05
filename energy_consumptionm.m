% Clear all variables and close all figures
clear all;
close all;
clc;

% Load solar output data
solar_data = readtable('martian_year_solar_output.csv');
solar_output = solar_data.Solar_Output_kWh;

% Load energy consumption data
energy_data = readtable('martian_year_total_energy_consumption.csv');
energy_consumption = energy_data.Total_Energy_Consumption_kWh;

% Normalize solar output and energy consumption data
min_solar_output = min(solar_output);
max_solar_output = max(solar_output);
solar_output_norm = (solar_output - min_solar_output) / (max_solar_output - min_solar_output);

min_consumption = min(energy_consumption);
max_consumption = max(energy_consumption);
energy_consumption_norm = (energy_consumption - min_consumption) / (max_consumption - min_consumption);

% Define sequence length (past 24 hours)
sequence_length = 24;

% Define season ranges based on Martian year
spring_range = 1:194*24;
summer_range = (194*24+1):(194+178)*24;
autumn_range = ((194+178)*24+1):(194+178+142)*24;
winter_range = ((194+178+142)*24+1):(668.6*24); % Approximate total Martian sols

% Reverse normalization functions
reverseNormSolar = @(data) data * (max_solar_output - min_solar_output) + min_solar_output;
reverseNormConsumption = @(data) data * (max_consumption - min_consumption) + min_consumption;

% Prepare figure for seasonal plots
figure('Units', 'normalized', 'Position', [0, 0, 1, 0.8]);

% Plot solar output and energy consumption for each season
% Spring
spring_start = spring_range(1);
plotSingleSol(solar_output_norm, energy_consumption_norm, spring_start, 1, 'Spring', reverseNormSolar, reverseNormConsumption);

% Summer
summer_start = summer_range(1);
plotSingleSol(solar_output_norm, energy_consumption_norm, summer_start, 2, 'Summer', reverseNormSolar, reverseNormConsumption);

% Autumn
autumn_start = autumn_range(1);
plotSingleSol(solar_output_norm, energy_consumption_norm, autumn_start, 3, 'Autumn', reverseNormSolar, reverseNormConsumption);

% Winter
winter_start = winter_range(1);
plotSingleSol(solar_output_norm, energy_consumption_norm, winter_start, 4, 'Winter', reverseNormSolar, reverseNormConsumption);

% Dust Storm scenario
if ismember('Dust_Storm', solar_data.Properties.VariableNames)
    dust_storm_start = find(solar_data.Dust_Storm == 1, 1); % Assuming 'Dust_Storm' is a binary column in your data
else
    dust_storm_start = length(solar_output_norm) - 2*24; % Last 2 days if no column is found
end

plotSingleSol(solar_output_norm, energy_consumption_norm, dust_storm_start, 5, 'Dust Storm', reverseNormSolar, reverseNormConsumption);

% Adjust subplot layouts
subplot(2, 3, 6);
axis off; % Empty subplot

% Add overall title
sgtitle('Solar Output and Energy Consumption Over a Single Sol for Different Conditions');

%% Function definitions

function plotSingleSol(solar_norm, consumption_norm, range_start, subplot_position, title_text, reverseNormSolar, reverseNormConsumption)
    % Extract one sol of data
    sol_hours = 24; % Using 24-hour format for Martian sol representation
    num_points = sol_hours;
    % Ensure we don't exceed data length
    if range_start + num_points - 1 > length(solar_norm)
        num_points = length(solar_norm) - range_start + 1;
    end
    solar_sol = solar_norm(range_start : range_start + num_points - 1);
    consumption_sol = consumption_norm(range_start : range_start + num_points - 1);
    
    % Generate x-axis in hours
    x_hours = 1:num_points;
    
    % Plot
    subplot(2, 3, subplot_position);
    
    % Plot Solar Output
    yyaxis left;
    plot(x_hours, reverseNormSolar(solar_sol), 'b', 'LineWidth', 1.5); % Solar output in blue
    ylabel('Solar Output (kWh)');
    ylim([0, max(reverseNormSolar(solar_norm))]); % Adjust to max solar output for scale consistency
    
    % Plot Energy Consumption
    yyaxis right;
    plot(x_hours, reverseNormConsumption(consumption_sol), 'r', 'LineWidth', 1.5); % Energy consumption in red
    ylabel('Energy Consumption (kWh)');
    ylim([0, max(reverseNormConsumption(consumption_norm))]); % Adjust to max consumption for scale consistency
    
    title([title_text ' Solar Output and Energy Consumption']);
    xlabel('Hour');
    grid on;
    xlim([1, num_points]);
    xticks(0:4:num_points);
end
