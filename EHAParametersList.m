% Peter Jang - AERO 390 - Variables List
clc;clear;
Jm = 0.01150591; %Electric Motor Rotor Moment of Inertia (in-lb-sec2)
Bm = 0.0177014916; %Electro-mechanical damping (in*lb)
Dm = 0.93; %Pump Displacement Constant (in^3/rev)
A = 3.33;%Piston Area (inches^2) 
Be = 99495.9; %Elastic bulk modulus (psi)
V = 22.944928; %Piston Chamber Volume (in^3)
Ks = (V)/(Be); %Effective hydraulic stiffness
Ct = 0.3525;%Leakage coefficient (in^2/s*psi)
Mp = 0.05698; %Piston Mass (lbf*s^2/in)
St= 554.9; %Spoiler Area (in^2)
Jl = 2.9296; %Spoiler moment of inertia (in*lb*s^2)
Rh = 0.93; %Horn's Length - same as moment arm? (in)
Bp = 0.571; %Piston damping lb*sec*in^-1
Bl = 0.006; %Spoiler damping lb-sec/in 
rho = 3.39699E-7; %Air density at cruise speed

U = 9521.6; %true airspeed at cruise in/s
q = (1/2)*rho*U*U; %Dynamic pressure in psi
Cha = 0.5; %Hinge moment coefficient with respect to AOA. 
alpha = 0; %Angle of attack. Need to double check
Chd = 0.5; %Hinge moment coefficient with respect to deflection. 
theta_l = 0; %Spoiler deflection. 

% --- run Simulink model ---
sim('FinalEHA_Model.slx',50);   % assumes outputs t, d_in, d_out in workspace

% --- original full signals ---
y_full = d_out;      % response
u_full = d_in;       % input
t_full = t;          % time vector

% --- limit to first 10 seconds ---
tmax = 5;
idx   = t_full <= tmax;      % logical index for t <= 10

t_vec = t_full(idx);         % truncated time vector (0–10 s)
y     = y_full(idx);         % truncated response
u     = u_full(idx);         % truncated input

% --- compute step-response metrics on truncated data ---
N      = numel(y);
win    = min(50, N);
y_final = mean(y(end-win+1:end));

info = stepinfo(y, t_vec, y_final);
ts   = info.SettlingTime;
Mp   = info.Overshoot;

% Display in Command Window
fprintf('Settling time (0–5 s window) = %.4f s\n', ts);
fprintf('Overshoot (0–5 s window)     = %.2f %%\n', Mp);

% --- plot (0–5 s) ---
figure(1);
plot(t_vec, u, '-b', 'LineWidth', 1.5); hold on;
plot(t_vec, y, '-r', 'LineWidth', 1.5);

% optional: mark ts and peak using t_vec/y only (still within 0–10 s)


% Mark settling time and peak
plot(ts, interp1(t_vec, y, ts), 'ko', 'MarkerFaceColor', 'k');      % settling point
[~, idx_peak] = max(y);
plot(t_vec(idx_peak), y(idx_peak), 'ks', 'MarkerFaceColor', 'g');   % peak point

title('Commanded & Actual Deflection Response Time');
xlabel('Time (s)');
ylabel('Deflection (θ)');
legend('Commanded','Actual','Settling time','Peak','Location','Best');
grid on;
hold off;

%Right Multifunctional spoilers
R1_mfs_in = d_in;
R1_mfs_out = d_out;
R2_mfs_in = d_in1;
R2_mfs_out = d_out1;

%Left Multifunctional spoilers

L1_mfs_in = d_in2;
L1_mfs_out = d_out2;
L2_mfs_in = d_in3;
L2_mfs_out = d_out3;

figure(2);
subplot(3,1,1);
plot(t,aircraft_phi_dot,'-b');
title('Aircraft Roll Rate (NED Reference)')
xlabel('Time (s)');
ylabel('Roll Rate $\dot{\varphi}$','Interpreter','latex');

subplot(3,1,2);
plot(t,R1_mfs_in,'-r');
hold on;
plot(t,R1_mfs_out,'-b');
hold off;
title('Right Multifunctional Spoiler Deflection')
xlabel('Time (s)');
ylabel('Deflection θ')
legend('Commanded','Actual');

subplot(3,1,3);
plot(t,L1_mfs_in,'-r');
hold on;
plot(t,L1_mfs_out,'-b');
hold off;
title('Left Multifunctional Spoiler Deflection')
xlabel('Time (s)');
ylabel('Deflection θ');
legend('Commanded','Actual');

sensordata = sensor_feedback;
figure(3);
plot(t,sensordata,'-b');
xlabel('Time (s)');
ylabel('Amplitude');
title('Sensor Noise Simulation on Feedback Path');

