
% EJERCICIO 2 (FIGURAS 1,2,3)
clear all; close all; clc;


t_trans = 0 : 1e-5 : 0.015;

% Ecuación a) Respuesta al Escalón
y_escalon = 0.4167 + 6.3437.*exp(-600.*t_trans) - 6.7604.*exp(-4000.*t_trans) - 23235.29.*t_trans.*exp(-4000.*t_trans);

% Ecuación b) Respuesta al Impulso
y_impulso = -3806.23.*exp(-600.*t_trans) + 3806.23.*exp(-4000.*t_trans) + 92.94e6.*t_trans.*exp(-4000.*t_trans);

t_seno = 0 : 1e-5 : 0.05;

% Ecuación c) Respuesta a Señal Senoidal 
fase_rad = 21.27 * (pi / 180);
y_seno = 3.54 .* sin(628.3.*t_seno + fase_rad);


figure('Name', 'Punto 2 - Respuestas Analíticas');

% Gráfico 1: Escalón
subplot(3, 1, 1);
plot(t_trans, y_escalon, 'b', 'LineWidth', 1.5);
grid on;
title('Respuesta Analítica al Escalón', 'FontSize', 11, 'FontWeight', 'bold');
xlabel('Tiempo [s]');
ylabel('Amplitud [V]');

% Gráfico 2: Impulso
subplot(3, 1, 2);
plot(t_trans, y_impulso, 'r', 'LineWidth', 1.5);
grid on;
title('Respuesta Analítica al Impulso', 'FontSize', 11, 'FontWeight', 'bold');
xlabel('Tiempo [s]');
ylabel('Amplitud');

% Gráfico 3: Senoidal
subplot(3, 1, 3);
plot(t_seno, y_seno, 'g', 'LineWidth', 1.5);
grid on;
title('Respuesta Analítica a Señal Senoidal (100 Hz)', 'FontSize', 11, 'FontWeight', 'bold');
xlabel('Tiempo [s]');
ylabel('Amplitud [V]');

s = tf('s');

H_ideal = 80e6 * (s + 50) / ((s + 600)*(s^2 + 8000*s + 16e6));

H_norm = 80.643e6 * (s + 50) / ((s + 606.06)*(s^2 + 8032.12*s + 16.128e6));

% --- a. Diagramas de Bode ---
figure;
bode(H_ideal, 'b', H_norm, 'r--');
grid on;
title('Bode: Transferencia Ideal vs Normalizada');
legend('Ideal', 'Normalizada');

% --- b. Respuesta al Escalón ---
figure;
step(H_ideal, 'b', H_norm, 'r--');
grid on;
title('Respuesta al Escalón Unitario');
legend('Ideal', 'Normalizada');

% --- c. Respuesta al Impulso ---
figure;
impulse(H_ideal, 'b', H_norm, 'r--');
grid on;
title('Respuesta al Impulso');
legend('Ideal', 'Normalizada');

% --- d. Respuesta a señales Senoidales (3 frecuencias) ---
% Elegimos: 1hz, 636Hz, 10000Hz
f_seno = [1, 636, 10000];
figure;
sgtitle('Respuesta a Señales Senoidales');

for i = 1:3
    subplot(3, 1, i);
    t = 0 : 1/(100*f_seno(i)) : 5/f_seno(i); % 5 ciclos
    u = sin(2*pi*f_seno(i)*t);
    
    [y_ideal, t_out] = lsim(H_ideal, u, t);
    [y_norm, ~] = lsim(H_norm, u, t);
    
    plot(t_out, u, 'k:', t_out, y_ideal, 'b', t_out, y_norm, 'r--');
    grid on;
    title(['Frecuencia: ', num2str(f_seno(i)), ' Hz']);
    legend('Entrada', 'Salida Ideal', 'Salida Norm.');
end

% --- e. Respuesta a señales Cuadradas (3 frecuencias) ---

figure;
sgtitle('Respuesta a Señales Cuadradas');

for i = 1:3
    subplot(3, 1, i);
    t = 0 : 1/(100*f_seno(i)) : 5/f_seno(i);
    u = sign(sin(2*pi*f_seno(i)*t)); % Genera onda cuadrada sin toolboxes extra
    
    [y_ideal, t_out] = lsim(H_ideal, u, t);
    [y_norm, ~] = lsim(H_norm, u, t);
    
    plot(t_out, u, 'k:', t_out, y_ideal, 'b', t_out, y_norm, 'r--');
    grid on;
    title(['Frecuencia: ', num2str(f_seno(i)), ' Hz']);
    legend('Entrada', 'Salida Ideal', 'Salida Norm.');
end

% EJERCICIO 7 (FIGURAS 9,10,11,12,13,14,15,16)

script_dir = fileparts(mfilename('fullpath'));
datos_dir = fullfile(script_dir, '..', 'simulacion', 'datos');

% Para ver los graficos de 1hz, 636hz o 10khz, cambiar aca la frecuencia
frecuencia = 1; 

if frecuencia == 1
    t_end = 3;       
    paso = 1e-4;     
elseif frecuencia == 636
    t_end = 0.015;    
    paso = 1e-6;
else
    t_end = 0.002;   
    paso = 1e-7;
end

t_matlab = 0 : paso : t_end;

u_entrada = sin(2 * pi * frecuencia * t_matlab); 

[y_matlab, t_out] = lsim(H_norm, u_entrada, t_matlab);


% aca cambiar el nombre por la señal txt exportada desde ltspice que queres evaluar 
fid = fopen(fullfile(datos_dir, 'seno1hz.txt'), 'r'); 

datos_crudos = textscan(fid, '%f %f', 'HeaderLines', 1);
fclose(fid);

t_spice = datos_crudos{1};    
y_spice = datos_crudos{2};   

figure('Color', 'w', 'Name', ['Superposición Senoidal ', num2str(frecuencia), ' Hz']);

plot(t_matlab, u_entrada, 'Color', [0.7 0.7 0.7], 'LineStyle', ':', 'LineWidth', 1.5);
hold on;

plot(t_out, y_matlab, 'b', 'LineWidth', 3); 

plot(t_spice, y_spice, 'r--', 'LineWidth', 2); 
grid on;

title(['Validación de Hardware: Señal Senoidal a ', num2str(frecuencia), ' Hz'], 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Tiempo [s]', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Amplitud [V]', 'FontSize', 11, 'FontWeight', 'bold');
legend('Entrada (Referencia)', 'Teórico Normalizado', 'Componentes Reales (LTSpice)', 'Location', 'northeast');
set(gca, 'FontSize', 11);

xlim([0 t_end]);



% ----SEÑAL CUADRADA---- 


% --- ELEGÍR LA FRECUENCIA ACÁ (Ej: 1, 636, o 10000) ---
frecuencia = 636; 

if frecuencia == 1
    t_end = 3;       
    paso = 1e-5;     
elseif frecuencia == 636
    t_end = 0.015;   
    paso = 1e-6;
else
    t_end = 0.002;   
    paso = 1e-7;
end

t_matlab = 0 : paso : t_end;

u_entrada = sign(sin(2 * pi * frecuencia * t_matlab)); 

[y_matlab, t_out] = lsim(H_norm, u_entrada, t_matlab);


% aca cambiar este nombre por el archivo .txt exportado desde ltspice 
fid = fopen(fullfile(datos_dir, 'cuadrada636hz.txt'), 'r'); 

datos_crudos = textscan(fid, '%f %f', 'HeaderLines', 1);
fclose(fid);

t_spice = datos_crudos{1};   
y_spice = datos_crudos{2};    

figure('Color', 'w', 'Name', ['Superposición Cuadrada ', num2str(frecuencia), ' Hz']);

plot(t_matlab, u_entrada, 'Color', [0.7 0.7 0.7], 'LineStyle', ':', 'LineWidth', 1.5);
hold on;

plot(t_out, y_matlab, 'b', 'LineWidth', 3); 

plot(t_spice, y_spice, 'r--', 'LineWidth', 2); 
grid on;

title(['Validación de Hardware: Onda Cuadrada a ', num2str(frecuencia), ' Hz'], 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Tiempo [s]', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Amplitud [V]', 'FontSize', 11, 'FontWeight', 'bold');
legend('Entrada (-1V a 1V)', 'Teórico Normalizado', 'Componentes Reales (LTSpice)', 'Location', 'northeast');
set(gca, 'FontSize', 11);

xlim([0 t_end]);


% ----- ESCALON -----


t_matlab = 0 : 1e-5 : 0.015;

[y_matlab, t_out] = step(H_norm, t_matlab); 


fid = fopen(fullfile(datos_dir, 'escalon.txt'), 'r'); 

datos_crudos = textscan(fid, '%f %f', 'HeaderLines', 1);
fclose(fid);

t_spice = datos_crudos{1};    
y_spice = datos_crudos{2};    

figure('Color', 'w', 'Name', 'Superposición Escalón');

u_escalon = ones(size(t_out));
u_escalon(1) = 0; 
plot(t_out, u_escalon, 'Color', [0.7 0.7 0.7], 'LineStyle', ':', 'LineWidth', 1.5);
hold on;

plot(t_out, y_matlab, 'b', 'LineWidth', 3); 

plot(t_spice, y_spice, 'r--', 'LineWidth', 2); 
grid on;

title('Validación de Hardware: Respuesta al Escalón', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Tiempo [s]', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Amplitud [V]', 'FontSize', 11, 'FontWeight', 'bold');
legend('Entrada Ideal (1V)', 'Teórico Normalizado', 'Componentes Reales (LTSpice)', 'Location', 'northeast');
set(gca, 'FontSize', 11);

xlim([0 0.015]);




% ---- Superposición Bode ----

[mag_teo, phase_teo, w_teo_rad] = bode(H_norm);

% Acomodamos las matrices 3D a vectores 1D
mag_teo_db = 20*log10(squeeze(mag_teo));
phase_teo_deg = squeeze(phase_teo);

fid = fopen(fullfile(datos_dir, 'bode.txt'), 'r');

datos_crudos = textscan(fid, '%f %f %f');
fclose(fid);

freq_spice_hz = datos_crudos{1};   
mag_spice_db = datos_crudos{2};    
phase_spice_deg = datos_crudos{3};  

w_spice_rad = freq_spice_hz * 2 * pi;

figure('Color', 'w', 'Name', 'Superposición Bode Completo', 'Position', [100, 100, 800, 600]);

subplot(2, 1, 1);
semilogx(w_teo_rad, mag_teo_db, 'b', 'LineWidth', 3); 
hold on;
semilogx(w_spice_rad, mag_spice_db, 'r--', 'LineWidth', 2); 
grid on;
title('Validación de Hardware: Diagrama de Bode', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Magnitud [dB]', 'FontSize', 11, 'FontWeight', 'bold');
legend('Teórico (MATLAB)', 'Real (LTSpice)', 'Location', 'southwest');
set(gca, 'FontSize', 11);


subplot(2, 1, 2);
semilogx(w_teo_rad, phase_teo_deg, 'b', 'LineWidth', 3); 
hold on;
semilogx(w_spice_rad, phase_spice_deg, 'r--', 'LineWidth', 2); 
grid on;
xlabel('Frecuencia [rad/s]', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Fase [°]', 'FontSize', 11, 'FontWeight', 'bold');
set(gca, 'FontSize', 11);