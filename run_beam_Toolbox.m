%% Toolbox Core: Structural Component Selection Engine
% By: Addison Mooney

% Purpose: Loops through the dataset to check requirements needed for the beam
% to succeed


clear;
clc;
close all;

disp('--- Initializing Steel Design Toolbox ---');

%% 1. Check & Use Dataset 
if ~isfile('beam_dataset.mat')
    error('Missing Dataset: Run "create_toolbox_dataset.m" first to create the data asset.');
end

% Load the file. It should instantly say 'steel_database' into the workspace
load('beam_dataset.mat');
fprintf('Natively loaded database containing %d standard sections.\n', height(steel_database));

%% 2. Design Boundary Constraints (user parameters)
span_ft = 24.5;                % Span distance of the beam (ft)
w_dead  = 0.65;                % Superimposed uniform dead load (kip/ft)
w_live  = 0.85;                % Uniform live load (kip/ft)
f_yield = 50.0;                % Steel yield point stress Fy (ksi)
mod_E   = 29000.0;             % Modulus of Elasticity/Stiffness E (ksi)
defl_limit_ratio = 360.0;      % Deflection limit criteria denominator (L/360)

%% 3. Algorithmic Analysis & Optimization Loop
% This loop processes every section inside the dataset table
num_shapes = height(steel_database);

% Setup basic tracking vectors to hold the calculation outputs
bending_ratios = zeros(num_shapes, 1);
shear_ratios   = zeros(num_shapes, 1);
defl_ratios    = zeros(num_shapes, 1);
passes_code    = false(num_shapes, 1);
efficiency_idx = zeros(num_shapes, 1);

for i = 1:num_shapes
    % Read each line cleanly out of our loaded table array
    lbl = steel_database.AISC_Manual_Label{i};
    weight_plf = steel_database.W(i);
    depth_in   = steel_database.d(i);
    thickness_tw = steel_database.tw(i);
    inertia_Ix = steel_database.Ix(i);
    modulus_Zx = steel_database.Zx(i);
    
    % A. Integrate beam structural self-weight into dead load profile
    beam_self_weight = weight_plf / 1000;            % convert lbs/ft to kips/ft
    total_dead_load  = w_dead + beam_self_weight;
    
    % B. Apply standard LRFD factored design combinations
    wu = (1.2 * total_dead_load) + (1.6 * w_live);
    
    % C. Flexural Bending Check (Demand Moment vs Design Resistance)
    Mu = (wu * span_ft^2) / 8;                      % Structural demand moment (kip-ft)
    phiMn = (0.9 * f_yield * modulus_Zx) / 12;      % LRFD standard capacity (kip-ft)
    bending_ratios(i) = Mu / phiMn;
    
    % D. Web Shear Yielding Check (Demand Shear Force vs Design Shear Capacity)
    Vu = (wu * span_ft) / 2;                                  % Structural shear demand (kips)
    phiVn = 1.0 * 0.6 * f_yield * depth_in * thickness_tw;    % Shear capacity (kips)
    shear_ratios(i) = Vu / phiVn;
    
    % E. Deflection Check (Unfactored Live Load Sag vs Permitted Sag)
    span_inches = span_ft * 12;                                                     % convert feet to inches
    w_live_inch = w_live / 12;                                                      % convert kip/ft to kip/inch
    actual_sag  = (5 * w_live_inch * span_inches^4) / (384 * mod_E * inertia_Ix);   % mid-span deflection
    allowed_sag = span_inches / defl_limit_ratio;                                   % permissible sag limit
    defl_ratios(i) = actual_sag / allowed_sag;
    
    % F. Unique Structural Optimization Score Calculation
    % Evaluates max load utilization divided by structural element mass
    worst_case_use = max([bending_ratios(i), shear_ratios(i), defl_ratios(i)]);
    efficiency_idx(i) = (worst_case_use / weight_plf) * 10000;
    
    % Check if structural elements satisfy all safety thresholds simultaneously
    if (bending_ratios(i) <= 1.0) && (shear_ratios(i) <= 1.0) && (defl_ratios(i) <= 1.0)
        passes_code(i) = true;
    end
end

% Append computed data directly onto our workspace data table
steel_database.BendingRatio    = bending_ratios;
steel_database.ShearRatio      = shear_ratios;
steel_database.DeflectionRatio = defl_ratios;
steel_database.EfficiencyIndex = efficiency_idx;
steel_database.Passes          = passes_code;

%% 4. Isolate and Discover System Optimum
valid_beams = steel_database(steel_database.Passes == true, :);
sorted_beams = sortrows(valid_beams, 'W');
best_beam = sorted_beams(1, :);

%% 5. Data Set Plot Visualization
figure('Name', 'Design Optimization Space Analysis', 'Color', [1 1 1]);
hold on;
grid on;

% Draw visual scatter distributions tracking passing vs failing structural components
scatter(steel_database.W(steel_database.Passes == false), ...
        max([steel_database.BendingRatio(steel_database.Passes == false), ...
             steel_database.ShearRatio(steel_database.Passes == false), ...
             steel_database.DeflectionRatio(steel_database.Passes == false)], [], 2), ...
        40, [0.8 0.3 0.3], 'filled', 'DisplayName', 'Fails Code Criteria');

scatter(steel_database.W(steel_database.Passes == true), ...
        max([steel_database.BendingRatio(steel_database.Passes == true), ...
             steel_database.ShearRatio(steel_database.Passes == true), ...
             steel_database.DeflectionRatio(steel_database.Passes == true)], [], 2), ...
        55, [0.2 0.6 0.4], 'filled', 'DisplayName', 'Safe Section Option');

% Highlight the optimal selection
plot(best_beam.W, max([best_beam.BendingRatio, best_beam.ShearRatio, best_beam.DeflectionRatio]), ...
     'p', 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', [0 0 0], 'MarkerSize', 15, 'LineWidth', 1.2, ...
     'DisplayName', 'Optimum Choice');

% Plot safety threshold benchmark
plot([min(steel_database.W)-5, max(steel_database.W)+5], [1.0 1.0], 'r--', 'LineWidth', 1.5, 'DisplayName', 'AISC Max Limit (1.0)');

title('AISC-LRFD Structural Performance Profile Map');
xlabel('Beam Self-Weight Footprint (lbs / ft)');
ylabel('Peak Structural Demand / Capacity Ratio');
legend('Location', 'northeast');
hold off;

%% 6. Print Summary Insight Report
disp(' ');
disp('======================================================================');
disp('                 DESIGN CALCULATOR CONSOLE REPORT                     ');
disp('======================================================================');
fprintf('OPTIMAL PROFILE SELECTION : %s \n', best_beam.AISC_Manual_Label{1});
fprintf('MINIMUM WEIGHT METRIC     : %.1f lbs/ft \n', best_beam.W);
fprintf('SECTION PROFILE WIDTHS    : d = %.2f in, tw = %.3f in\n', best_beam.d, best_beam.tw);
disp('----------------------------------------------------------------------');
fprintf('  [*] Bending Flexure Ratio  : %.3f \n', best_beam.BendingRatio);
fprintf('  [*] Vertical Web Shear Ratio: %.3f \n', best_beam.ShearRatio);
fprintf('  [*] Live Deflection Ratio  : %.3f \n', best_beam.DeflectionRatio);
disp('======================================================================');

%% 7. Application Interface (Interactive GUI Builder)
% Builds a local interactive window to explore the problem parameters live
fig_app = uifigure('Name', 'Interactive Beam Sizing App', 'Position', [100 100 400 250]);

uilabel(fig_app, 'Text', 'Adjust Span Length Live (ft):', 'Position', [30 180 200 22], 'FontWeight', 'bold');
slider_span = uislider(fig_app, 'Limits', [10 40], 'Value', span_ft, 'Position', [30 150 340 3]);

uilabel(fig_app, 'Text', 'Adjust Uniform Live Load (kip/ft):', 'Position', [30 100 200 22], 'FontWeight', 'bold');
slider_load = uislider(fig_app, 'Limits', [0.1 2.0], 'Value', w_live, 'Position', [30 70 340 3]);

btn_calc = uibutton(fig_app, 'Text', 'Recalculate Optimum Profile', ...
    'Position', [100 15 200 35], 'FontWeight', 'bold', 'BackgroundColor', [0.2 0.5 0.8], 'FontColor', [1 1 1]);

% Configure simple callback trigger button routine
btn_calc.ButtonPushedFcn = @(btn, event) run_app_calc(slider_span.Value, slider_load.Value, steel_database, w_dead, f_yield, mod_E, defl_limit_ratio);

function run_app_calc(app_span, app_wl, db_app, app_wd, app_fy, app_e, app_lim)
% Callback calculator function triggered interactively by user interface buttons
    for k = 1:height(db_app)
        wu_app = (1.2 * (app_wd + (db_app.W(k)/1000))) + (1.6 * app_wl);
        mu_app = (wu_app * app_span^2) / 8;
        phiMn_app = (0.9 * app_fy * db_app.Zx(k)) / 12;
        br_app = mu_app / phiMn_app;
        
        vu_app = (wu_app * app_span) / 2;
        phiVn_app = 1.0 * 0.6 * app_fy * db_app.d(k) * db_app.tw(k);
        sr_app = vu_app / phiVn_app;
        
        sag_app = (5 * (app_wl/12) * (app_span*12)^4) / (384 * app_e * db_app.Ix(k));
        dr_app = sag_app / ((app_span*12)/app_lim);
        
        db_app.Passes(k) = (br_app <= 1.0) && (sr_app <= 1.0) && (dr_app <= 1.0);
    end
    pool = db_app(db_app.Passes == true, :);
    if isempty(pool)
        uialert(gcbf, 'No available shapes pass these high inputs!', 'Calculation Output');
    else
        pool = sortrows(pool, 'W');
        msg = sprintf('At a %.1fft span and %.2f kip/ft load, the lightest safe wide-flange beam choice is a: %s', app_span, app_wl, pool.AISC_Manual_Label{1});
        uialert(fig_app, msg, 'App Sizing Results', 'Icon', 'info');
    end
end
