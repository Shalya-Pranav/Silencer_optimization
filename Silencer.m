% Parametric Study of Silencer Cooling Fins
clear; clc;

%% 1. Engine & Exhaust Constants (The "Source")
displacement = 150e-6; % 150cc in m^3
rpm = 5000;
vol_eff = 0.85;
rho_air = 1.225; % kg/m^3
cp_gas = 1100; % J/kgK
T_gas = 450 + 273.15; % Gas temp in Kelvin (450C)
T_amb = 30 + 273.15; % Ambient temp in Kelvin (30C)

% Calculate Mass Flow and Qin
m_dot = (displacement * rpm / (2 * 60)) * vol_eff * rho_air;
Q_in = m_dot * cp_gas * (T_gas - T_amb); % Total Heat available (Watts)

%% 2. Silencer & Fin Geometry
D_shell = 0.12; % 120mm
L_shell = 0.35; % 350mm
k_steel = 45; % Thermal conductivity
%h_conv = 25; % Convection coefficient (at ~40km/h)
t_fin = 0.003; % 3mm thickness
r_i = D_shell/2;
r_o = r_i + 0.02; % 20mm fin height

%% Updated Heat Transfer Coefficient Calculation
bike_speed_kmh = 20; % Input speed in km/h
v_inf = bike_speed_kmh / 3.6; % Convert to m/s

% Air properties at ~300K (Standard)
rho_air = 1.161; 
mu_air = 1.846e-5; % Dynamic viscosity
k_air = 0.0263; % Thermal conductivity of air
Pr = 0.707; % Prandtl number for air

% 1. Reynolds Number (Re = rho * v * D / mu)
Re = (rho_air * v_inf * D_shell) / mu_air;

% 2. Nusselt Number (Churchill and Bernstein Correlation for Cylinder in Cross-flow)
Nu = 0.3 + ( (0.62 * Re^0.5 * Pr^(1/3)) / (1 + (0.4/Pr)^(2/3))^0.25 ) * ...
     (1 + (Re/282000)^0.58 )^0.8;

% 3. Calculate h (h = Nu * k_air / D_shell)
h_conv = Nu * k_air / D_shell;

fprintf('Calculated Convection Coefficient (h): %.2f W/m^2K\n', h_conv);
%% 3. Parametric Loop
num_fins_range = 0:2:50; % Testing 0 to 50 fins
T_surface = zeros(size(num_fins_range));
Life_Increase = zeros(size(num_fins_range));

for i = 1:length(num_fins_range)
    N = num_fins_range(i);
    
    % Areas
    A_shell = pi * D_shell * L_shell;
    A_fin_one = 2 * pi * (r_o^2 - r_i^2);
    A_fins_total = N * A_fin_one;
    
    % Fin Efficiency (m * L calculation)
    m = sqrt((2 * h_conv) / (k_steel * t_fin));
    L_fin = r_o - r_i;
    eta_f = tanh(m * L_fin) / (m * L_fin);
    
    % Total Effective Area
    A_eff = A_shell + (eta_f * A_fins_total);
    
    % Resulting Surface Temperature
    % Q = h * A_eff * (T_s - T_amb) -> T_s = T_amb + Q/(h*A_eff)
    T_surface(i) = (T_amb - 273.15) + (Q_in / (h_conv * A_eff));
    
    % Life Increase (Arrhenius) relative to No Fins (T_surface(1))
    Ea = 80000; R = 8.314;
    if i > 1
        T1 = T_surface(1) + 273.15;
        T2 = T_surface(i) + 273.15;
        Life_Increase(i) = exp((Ea/R) * (1/T2 - 1/T1));
    else
        Life_Increase(i) = 1;
    end
end

%% 4. Plotting Results
figure;
yyaxis left
plot(num_fins_range, T_surface, '-bo', 'LineWidth', 1.5);
ylabel('Surface Temperature (°C)');
grid on; hold on;

yyaxis right
plot(num_fins_range, Life_Increase, '-rx', 'LineWidth', 1.5);
ylabel('Life Increase Factor (x)');
xlabel('Number of Fins');
title('Parametric Optimization: Silencer Life vs. No. of Fins');
legend('Temperature', 'Life Increase Factor');