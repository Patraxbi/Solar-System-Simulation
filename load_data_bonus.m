
close all; clear; clc;
masses = [1988410e24; 
          3.3e23;
          48.6e23;
          5.97e24;
          6.41e23;
          18.98e26;
          5.6e26;
          86.8e24;
          102e24;
   ];

initial_position = [-4.470772794755611E+05 -8.273985326989668E+05 1.947560817359929E+04;
                       2.725064248632629E+06 -6.967919063156946E+07 -5.898187403476402E+06;
                       4.454040129232414E+07 -9.993324598352417E+07 -3.937844064577505E+06;
                      -5.416982084927130E+07 1.361452641652643E+08 1.194537584231794E+04;
                       7.337451133959006E+07 -1.995816899394601E+08 -5.955788733671233E+06;
                      -2.657323352026117E+08 7.329716580925741E+08 2.906636419939727E+06;
                       1.421039893362940E+09 4.688605513852138E+07 -5.739494628336406E+07;
                       1.471984489619685E+09 2.515391574445671E+09 -9.727823126682401E+06;
                       4.468220946961854E+09 8.200001418869586E+07 -1.046633581782645E+08;
                       ];

initial_velocity = [1.237919831189809E-02  4.826954982630158E-04 -2.363383998640768E-04;
                      3.890320497387437E+01 4.741785526244825E+00 -3.179787216098212E+00;
                      3.166489333815866E+01 1.435724430266393E+01 -1.629335922078973E+00;
                     -2.820990464407884E+01 -1.097953811735318E+01 1.176862221218045E-03;
                      2.364274083909952E+01 1.051900545414123E+01 -3.592608632939194E-01;
                     -1.243794808031958E+01 -3.834249022697978E+00 2.942440079590722E-01;
                     -8.525040540901691E-01 9.634235541506838E+00 -1.339490156905483E-01;
                     -5.927630485955341E+00 3.122018531075013E+00 8.816523015429500E-02;
                     -1.351676704579018E-01 5.466126885530556E+00 -1.101634245985366E-01
                     ];

 % din km facem puf in metri
initial_position = 1000*initial_position;
initial_velocity = 1000*initial_velocity;

initial_position = initial_position';
initial_velocity = initial_velocity';
%% SIMULINK

% set up variabile din modelul de simulink
timeStop = 165 / 10 * 365 *24 * 60 * 60; % 165 / 10  ani să se vadă o zecime de la neptun
max_step = 60*60*10 % mercur are orbita de 88 zile -> 88 * 4 pct
% Asigură-te că modelul Simulink a fost rulat înainte de acest pas
fprintf('Rulez Simulink pentru %.1f ani...\n', 165 / 10);

try
    out = sim('tema_bonus.slx'); 
    ysim = out.simout;
     curiozitate = size(ysim.Data);
    t_sim = out.tout;
catch
    error('Eroare la rularea simulink. Verificati daca fisierul "tema_bonus.slx" este in path.');
end
%%
% Alege indexul planetei care vrei să fie la marginea graficului:
% 4 = Pământ (vezi detaliat primele planete)
% 5 = Marte (vezi tot sistemul interior)
% 6 = Jupiter (vezi și primul gigant gazos)
% 9 = Neptun (vezi tot, dar cele mici dispar)
limitPlanetIndex = 9; % LA 5 se vad cele centrale bine, la 9 se văd toate

% --- SCALARE PENTRU VIZUALIZARE ---
% Permute (transpose) the first two dimensions to get 9x3
reshapedData = permute(ysim.Data, [2, 1, 3]);

% --- CONFIGURARE SCALARE ---
% Folosim o putere < 1 pentru a apropia planetele îndepărtate
% și a le depărta pe cele apropiate, păstrând unghiurile corecte.
scalePower = 0.3; 
fprintf('Aplic scalare radiala (putere %.2f) pentru vizualizare...\n', scalePower);

% Copiem datele într-o structură separată pentru plotare
plotData = reshapedData; 
[numTotalPlanets, ~, numSteps] = size(plotData);

% Recalculăm pozițiile doar pentru grafic
for t = 1:numSteps
    for i = 1:numTotalPlanets 
        pos = reshapedData(i, :, t); % Vectorul poziție real [x, y, z]
        r = norm(pos);               % Distanța reală
        
        if r > 0
            % Păstrăm direcția înmulțind vectorul original cu (r_nou / r_vechi)
            scaleFactor = (r^scalePower) / r; 
            plotData(i, :, t) = pos * scaleFactor;
        end
    end
end

% --- Setup Grafic ---
planetNames = {'Sun', 'Mercury', 'Venus', 'Earth', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune'};
colors = lines(numTotalPlanets); 

% Desenăm până la limita cerută (sau maximul disponibil)
numPlanetsToDraw = min(limitPlanetIndex, numTotalPlanets);
fprintf('Desenăm primele %d corpuri cerești (SCALATE radial).\n', numPlanetsToDraw);

fg = figure('Color', 'white');
hold on; grid on; axis equal; view(3);

% Etichetele nu mai sunt în metri reali din cauza scalării
xlabel('X (unități scalate)'); ylabel('Y (unități scalate)'); zlabel('Z (unități scalate)');
title(['Solar System Animation (Scaled r^{', num2str(scalePower), '}) 16.5  yrs']);

% initialize Plot Objects
heads = gobjects(numPlanetsToDraw, 1); 
trails = gobjects(numPlanetsToDraw, 1); 
planetLabels = gobjects(numPlanetsToDraw, 1);
vectors = gobjects(numPlanetsToDraw, 1); 

for i = 1:numPlanetsToDraw
    % Initialize Trail (Line)
    trails(i) = plot3(NaN, NaN, NaN, 'Color', colors(i,:), 'LineWidth', 1);
    
    % Initialize Head (Dot)
    heads(i) = plot3(NaN, NaN, NaN, 'o', ...
        'MarkerFaceColor', colors(i,:), 'MarkerEdgeColor', 'none', 'MarkerSize', 6);
        
    % Initialize Label (Text)
    planetLabels(i) = text(NaN, NaN, NaN, planetNames{i}, ...
        'Color', colors(i,:), 'FontSize', 10, 'FontWeight', 'bold', ...
        'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'left');
    
    % Săgeata de la Soare la Planetă (Vectori scalati)
    if i > 1
        % quiver3 cu scale=0 desenează mărimea exactă a datelor (deja scalate)
        vectors(i) = quiver3(NaN, NaN, NaN, NaN, NaN, NaN, 0, ...
            'Color', colors(i,:), 'LineWidth', 1.0, 'MaxHeadSize', 0.5); 
    end
end

% Calculăm limita axelor bazat pe datele SCALATE ale planetei limită
% Folosim plotData, nu reshapedData
planetMax = max(max(abs(plotData(limitPlanetIndex, :, :))));
maxVal = planetMax * 1.1; 
xlim([-maxVal, maxVal]);
ylim([-maxVal, maxVal]);
zlim([-maxVal, maxVal]);

%%
% --- Animation Loop ---
disp('Starting animation 3D...');
for t = 1:numSteps
    
    % Extragem poziția Soarelui din datele SCALATE
    sunX = plotData(1, 1, t);
    sunY = plotData(1, 2, t);
    sunZ = plotData(1, 3, t);
    
    for i = 1:numPlanetsToDraw
        % Folosim plotData (SCALAT) pentru coordonate
        currentX = plotData(i, 1, t);
        currentY = plotData(i, 2, t);
        currentZ = plotData(i, 3, t);
        
        trailX = plotData(i, 1, 1:t);
        trailY = plotData(i, 2, 1:t);       
        trailZ = plotData(i, 3, 1:t);
        
        % Update objects
        set(heads(i), 'XData', currentX, 'YData', currentY, 'ZData', currentZ);
        set(trails(i), 'XData', trailX, 'YData', trailY, 'ZData', trailZ);
        set(planetLabels(i), 'Position', [currentX, currentY, currentZ]);
        
        % Update Vector
        if i > 1
            % Calculăm componentele vectorului în spațiul scalat
            vecU = currentX - sunX;
            vecV = currentY - sunY;
            vecW = currentZ - sunZ;
            
            set(vectors(i), ...
                'XData', sunX, 'YData', sunY, 'ZData', sunZ, ... % Originea
                'UData', vecU, 'VData', vecV, 'WData', vecW);    % Componentele
        end
    end
    
    drawnow limitrate; 
end
disp('Animation 3D complete.');
saveas(fg, 'Solar System Animation.png')

%% Grafice (distante Soare - Planete)

fprintf('Generez graficele de distanta...\n');
figure('Name', 'Distanta fata de Soare', 'Color', 'white');
hold on; grid on;

% Soarele este la indexul 1. Calculam distanta celorlalte corpuri fata de index 1.
% Nota: In simulare, si Soarele se misca putin, deci calculam distanta vectoriala.
pos_Sun = squeeze(reshapedData(1, :, :));
numPlanets = 9;

for i = 2:numPlanets
    pos_Planet = squeeze(reshapedData(i, :, :));
    dist_vec = pos_Planet - pos_Sun;
    dist_scalar = sqrt(sum(dist_vec.^2, 1)); % Norma L2
    
    % Plotare
    plot(t_sim / (24*3600), dist_scalar/1000, 'LineWidth', 1.5, 'DisplayName', planetNames{i});
end
xlabel('Timp (zile)');
ylabel('Distanta (km)');
title('Distanta corpurilor ceresti fata de Soare');
legend('show');

%% Animația 2D (Retrograde Motion)
idxMerc = 2;
idxEarth = 4;

%Extragem pozitiile (3 x Steps)
pos_Merc = squeeze(reshapedData(idxMerc, :, :));
pos_Earth = squeeze(reshapedData(idxEarth, :, :));

% Vectorul de pozitie relativa: r_Mercur - r_Pamant
r_rel = pos_Merc - pos_Earth; % 3 x Steps

% Coordonate Ecliptice (Ecuatiile 3a, 3b din PDF)
% lambda = atan2(y, x)
lambda_rad = atan2(r_rel(2,:), r_rel(1,:));

% r = norma vectorului relativ
r_mag = sqrt(sum(r_rel.^2, 1));

% beta = arcsin(z / r)
beta_rad = asin(r_rel(3,:) ./ r_mag);

% Conversie in grade
lambda_deg = rad2deg(lambda_rad);
beta_deg = rad2deg(beta_rad);

% --- Fixare pentru plotare (sa nu traga linie orizontala la saltul 180 -> -180) ---
trail_lambda = lambda_deg;
trail_beta = beta_deg;
jumpIdx = find(abs(diff(trail_lambda)) > 300);
trail_lambda(jumpIdx) = NaN;
trail_beta(jumpIdx) = NaN;

% Desenare Grafic Retrograd
fg = figure('Name', 'Miscare Retrograda', 'Color', 'white');
plot(trail_lambda, trail_beta, 'b-', 'LineWidth', 1.5); hold on;
plot(lambda_deg(end), beta_deg(end), 'ro', 'MarkerFaceColor', 'r'); % Pozitia finala
xlabel('Longitudine Ecliptica \lambda (grade)');
ylabel('Latitudine Ecliptica \beta (grade)');
title('Miscarea aparenta a lui Mercur vazuta de pe Pamant pe 16.5 ani');
grid on;
xlim([-180 180]);
saveas(fg, "miscare_retrograda_pe_cer.png");


%% SIMULARE RK4 PE 88 ZILE SI COMPARATIE TRAIECTORII
fprintf('\n--- Incepere calcul numeric RK4 (88 Zile) ---\n');

% --- CONFIGURARE ---
h_rk = 3600; % Pasul de integrare (1 ora pentru viteza, poti pune 600 pt precizie)
t_final_88 = 88 * 24 * 3600; % Exact 88 de zile in secunde

% Vectorizare conditii initiale
p0 = initial_position(:); 
v0 = initial_velocity(:); 
Y0 = [p0; v0]; 

% --- RULARE ALGORITM RK4 ---
num_steps = floor(t_final_88 / h_rk);
t_rk = 0:h_rk:(num_steps*h_rk); % Vectorul de timp RK4
Y_rk = zeros(length(Y0), length(t_rk));
Y_rk(:, 1) = Y0;

current_Y = Y0;
fprintf('Rulez RK4... ');
tic;
for k = 1:num_steps
    k1 = nbody_derivatives(current_Y, masses);
    k2 = nbody_derivatives(current_Y + 0.5*h_rk*k1, masses);
    k3 = nbody_derivatives(current_Y + 0.5*h_rk*k2, masses);
    k4 = nbody_derivatives(current_Y + h_rk*k3, masses);
    
    current_Y = current_Y + (h_rk/6)*(k1 + 2*k2 + 2*k3 + k4);
    Y_rk(:, k+1) = current_Y;
end
fprintf('Gata in %.2f secunde.\n', toc);

% --- PRELUCRARE DATE PAMANT (Index 4) ---
planet_idx = 4; % Pamant
idx_x = (planet_idx-1)*3 + 1;
idx_y = (planet_idx-1)*3 + 2;
idx_z = (planet_idx-1)*3 + 3;

% 1. Extragem Traiectoria RK4
rk_pos_earth = Y_rk([idx_x, idx_y, idx_z], :); % Matrice 3 x N_pasi

% 2. Extragem Traiectoria Simulink
% reshapedData este [Planete x 3 x Timp_Simulink]
sim_pos_earth_raw = squeeze(reshapedData(planet_idx, :, :)); % Matrice 3 x N_sim

% 3. Interpolam Simulink pe timpul RK4 pentru comparatie
% (Avem nevoie de puncte la aceleasi momente de timp pt a scadea vectorii)
sim_pos_earth_interp = interp1(t_sim, sim_pos_earth_raw', t_rk)';

% --- PLOT 1: TRAIECTORIA 3D (X, Y, Z) ---
fg = figure('Name', 'Traiectorie Pamant 3D (88 Zile)', 'Color', 'white');
hold on; grid on; axis equal; view(3);

% Plot Simulink
plot3(sim_pos_earth_interp(1,:), sim_pos_earth_interp(2,:), sim_pos_earth_interp(3,:), ...
    'b', 'LineWidth', 3, 'DisplayName', 'Simulink');

% Plot RK4 (Linie punctata ca sa se vada diferenta daca exista)
plot3(rk_pos_earth(1,:), rk_pos_earth(2,:), rk_pos_earth(3,:), ...
    'r--', 'LineWidth', 2, 'DisplayName', 'RK4 (Matlab)');

xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Traiectoria Pamantului: Comparatie RK4 vs Simulink (88 zile)');
legend('show');
saveas(fg, "Traiectorie Pamant 3D (88 Zile).png");

% --- PLOT 2: EROAREA PE MODUL |r_rk - r_sim| ---
% Calculam vectorul diferenta
diff_vec = rk_pos_earth - sim_pos_earth_interp; % 3 x N

% Calculam modulul erorii (Norma Euclidiana) la fiecare pas de timp
% sqrt( dx^2 + dy^2 + dz^2 )
error_modulus = sqrt(sum(diff_vec.^2, 1));

fg = figure('Name', 'Eroare Modul Pozitie', 'Color', 'white');
plot(t_rk / (24*3600), error_modulus, 'k', 'LineWidth', 1.5);
grid on;
xlabel('Timp (Zile)');
ylabel('Eroare Modul |r_{rk} - r_{sim}| (m)');
title('Eroarea de pozitie (Distanta Euclidiana) RK4 vs Simulink');
xlim([0 7]);

saveas(fg, "Eroare_modul_pozitie.png");
% Afisam eroarea maxima
fprintf('Eroarea maxima pe modul atinsa in 88 de zile: %.2e metri\n', max(error_modulus));

%% Functia Derivative 
function dY = nbody_derivatives(Y, m)
    G = 6.6743e-11;
    num_bodies = length(m);
    num_coords = num_bodies * 3;
    
    r = Y(1:num_coords);      
    v = Y(num_coords+1:end);  
    
    dr = v; 
    dv = zeros(num_coords, 1); 
    
    r_mat = reshape(r, 3, num_bodies);
    
    for i = 1:num_bodies
        acc = [0; 0; 0];
        for j = 1:num_bodies
            if i ~= j
                r_ij = r_mat(:, j) - r_mat(:, i);
                dist = norm(r_ij);
                acc = acc + G * m(j) * r_ij / (dist^3);
            end
        end
        idx_start = (i-1)*3 + 1;
        dv(idx_start : idx_start+2) = acc;
    end
    
    dY = [dr; dv];
end
