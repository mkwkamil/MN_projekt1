% Autor: Kamil Porębski
%
% Testy numeryczne, zbieżność i porównanie czasu.
% Skrypt testuje funkcję simpson2d na 6 funkcjach. 
% Liczy błędy, rząd zbieżności, porównuje czas działania wersji zwektoryzowanej z wersją z pętlami i zapisuje wykresy do sprawozdania.

clear; clc; close all;

%% Folder na wykresy
plot_dir = fullfile('..', 'sprawozdanie', 'wykresy');
if ~exist(plot_dir, 'dir')
    mkdir(plot_dir);
end

%% 6 funkcji do testów
% Format: {nazwa, funkcja, [a, b, c, d], wynik_dokładny}
f_runge = @(x,y) 1 ./ (1 + 25 * (x.^2 + y.^2));
I_runge = integral2(f_runge, -1, 1, -1, 1, 'AbsTol', 1e-14, 'RelTol', 1e-14);

cases = {
    '1. Gładka: sin(x)cos(y)',            @(x,y) sin(x).*cos(y),      [0, pi, 0, pi/2],  2;
    '2. Wielomian: x^8 + y^{10}',         @(x,y) x.^8 + y.^10,        [0, 1, 0, 1],      20/99;
    '3. Oscylująca: sin(15x)cos(15y)',    @(x,y) sin(15*x).*cos(15*y),[0, 1, 0, 1],      (1 - cos(15))*sin(15)/225;
    '4. Ostry pik (Runge)',               f_runge,                    [-1, 1, -1, 1],    I_runge;
    '5. Niegładka: |x - y|',              @(x,y) abs(x - y),          [0, 1, 0, 1],      1/3;
    '6. Osobliwość poch.: sqrt(x^2+y^2)', @(x,y) sqrt(x.^2 + y.^2),   [0, 1, 0, 1],      (sqrt(2) + log(1 + sqrt(2)))/3
};

num_cases = size(cases, 1);
n_vals = [2, 4, 8, 16, 32, 64, 128, 256];
num_n = length(n_vals);

%% Błędy i rząd zbieżności
abs_err = zeros(num_cases, num_n);
rel_err = zeros(num_cases, num_n);
emp_order = NaN(num_cases, num_n);

for c = 1:num_cases
    f = cases{c, 2};
    dom = cases{c, 3};
    I_exact = cases{c, 4};

    for k = 1:num_n
        n = n_vals(k);
        I_approx = simpson2d(f, dom(1), dom(2), dom(3), dom(4), n, n);
        abs_err(c, k) = abs(I_approx - I_exact);
        rel_err(c, k) = abs_err(c, k) / abs(I_exact);

        % Rząd zbieżności p = log2(E(n/2) / E(n))
        if k > 1 && abs_err(c, k) > 1e-15 && abs_err(c, k-1) > 1e-15
            emp_order(c, k) = log2(abs_err(c, k-1) / abs_err(c, k));
        end
    end
end

%% Tabela dla n = m = 64
idx_64 = find(n_vals == 64);
tabela_zbieznosc = table(string(cases(:, 1)), abs_err(:, idx_64), rel_err(:, idx_64), emp_order(:, idx_64), ...
    'VariableNames', {'Przypadek', 'Blad_bezwzgl_n64', 'Blad_wzgl_n64', 'Rzad_zbieznosci_p'});

fprintf('Błedy i rząd zbieżności dla n,m = 64\n\n');
disp(tabela_zbieznosc);

%% Wykres 1: zbieżność (skala log-log)
fig1 = figure('Position', [100, 100, 1000, 450]);
theme(fig1, 'light');

% Funkcje klasy C^4
subplot(1, 2, 1);
loglog(n_vals, abs_err(1, :), '-o', 'LineWidth', 1.5); hold on;
loglog(n_vals, abs_err(2, :), '-s', 'LineWidth', 1.5);
loglog(n_vals, abs_err(3, :), '-^', 'LineWidth', 1.5);
loglog(n_vals, abs_err(4, :), '-d', 'LineWidth', 1.5);
loglog(n_vals, 10 * n_vals.^(-4), '--k', 'LineWidth', 1.2);
grid on;
xlabel('Liczba podprzedziałów n = m');
ylabel('Błąd bezwzględny |I - S(f)|');
title('Funkcje gładkie (klasy C^4)');
legend({cases{1,1}, cases{2,1}, cases{3,1}, cases{4,1}, 'O(h^4)'}, 'Location', 'southwest');

% Funkcje niegładkie
subplot(1, 2, 2);
loglog(n_vals, abs_err(5, :), '-o', 'LineWidth', 1.5); hold on;
loglog(n_vals, abs_err(6, :), '-s', 'LineWidth', 1.5);
loglog(n_vals, 0.5 * n_vals.^(-2), '--k', 'LineWidth', 1.2);
loglog(n_vals, 0.5 * n_vals.^(-3), ':k', 'LineWidth', 1.2);
grid on;
xlabel('Liczba podprzedziałów n = m');
ylabel('Błąd bezwzględny |I - S(f)|');
title('Funkcje niespełniające założenia C^4');
legend({cases{5,1}, cases{6,1}, 'O(h^2)', 'O(h^3)'}, 'Location', 'southwest');

exportgraphics(fig1, fullfile(plot_dir, 'wykres_zbieznosc.png'), 'Resolution', 300);

%% Porównanie czasu: wektoryzacja vs pętle
n_bench = [50, 100, 200, 300, 400, 500, 1000];
num_b = length(n_bench);
t_vec = zeros(num_b, 1);
t_loop = zeros(num_b, 1);
f_bench = @(x,y) sin(x) .* cos(y);

for k = 1:num_b
    nb = n_bench(k);
    t_vec(k)  = timeit(@() simpson2d(f_bench, 0, pi, 0, pi/2, nb, nb));
    t_loop(k) = timeit(@() simpson2d_loop(f_bench, 0, pi, 0, pi/2, nb, nb));
end

przyspieszenie = t_loop ./ t_vec;
tabela_czas = table(n_bench.', t_vec, t_loop, przyspieszenie, ...
    'VariableNames', {'n_m', 'Czas_wektoryzacja_s', 'Czas_petle_s', 'Przyspieszenie_x'});

fprintf('\nPorównanie czasu\n\n');
disp(tabela_czas);

%% Wykres 2: czas wykonania
fig2 = figure('Position', [150, 150, 600, 450]);
theme(fig2, 'light');
loglog(n_bench, t_vec, '-o', 'LineWidth', 1.5); hold on;
loglog(n_bench, t_loop, '-s', 'LineWidth', 1.5);
grid on;
xlabel('Liczba podprzedziałów n = m');
ylabel('Czas wykonania [s]');
title('Porównanie czasu: wektoryzacja vs pętle');
legend({'simpson2d (zwektoryzowana)', 'simpson2d\_loop (pętle)'}, 'Location', 'northwest');

% exportgraphics(fig2, fullfile(plot_dir, 'wykres_czas.png'), 'Resolution', 300);