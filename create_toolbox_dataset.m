%% Database Initializer
% Run this file once to generate the .mat dataset.


clear;
clc;

% table structure that has real AISC manual values
AISC_Manual_Label = {'W8x18'; 'W10x22'; 'W12x26'; 'W14x30'; 'W16x31'; 'W18x35'; 'W21x44'; 'W24x55'; 'W27x84'; 'W30x99'};
W  = [18.0; 22.0; 26.0; 30.0; 31.0; 35.0; 44.0; 55.0; 84.0; 99.0];   % Weight (lbs/ft)
d  = [8.14; 10.17; 12.22; 13.84; 15.88; 17.70; 20.66; 23.57; 26.71; 29.65]; % Depth (in)
tw = [0.230; 0.240; 0.230; 0.270; 0.275; 0.300; 0.350; 0.395; 0.460; 0.520]; % Web thickness (in)
Ix = [61.9; 118.0; 204.0; 291.0; 375.0; 510.0; 843.0; 1350.0; 2850.0; 3990.0]; % Moment of Inertia (in^4)
Zx = [20.4; 26.0; 37.2; 47.3; 54.0; 66.5; 95.4; 134.0; 244.0; 312.0];  % Plastic Modulus (in^3)

% combine rows into a database table
steel_database = table(AISC_Manual_Label, W, d, tw, Ix, Zx);

% save as a file for the toolbox
save('beam_dataset.mat', 'steel_database');
disp('--> Success! Native database file "beam_dataset.mat" has been generated.');
