% Autor: Kamil Porębski
%
% Sprawdza poprawność funkcji simpson2d
% Skrypt uruchamia simpson2d na kilku prostych przykładach ze znanym wynikiem dokładnym i wypisuje tabelę błędów.

clear; clc;

%% Przykłady do testów
% Format: {nazwa, funkcja, [a, b, c, d], n, m, wynik_dokładny}
tests = {
    'Stała: 5',                      @(x,y) 5,                            [0, 2, 0, 3],      1,  1,  30;
    'Wielomian st. 3',               @(x,y) x.^3 + 2*x.^2.*y - y.^3 + 1,  [0, 1, 0, 2],      1,  1,  -1/6;
    'Wielomian st. 6-8 (n=2)',       @(x,y) x.^6 + y.^8,                  [0, 1, 0, 1],      2,  2,  16/63;
    'Wielomian st. 6-8 (n=10)',      @(x,y) x.^6 + y.^8,                  [0, 1, 0, 1],     10, 10,  16/63;
    'Trygonometryczna: sin*cos',     @(x,y) sin(x).*cos(y),               [0, pi, 0, pi/2],  8,  8,  2;
    'Wykładnicza: exp(x+y)',         @(x,y) exp(x + y),                   [0, 1, 0, 1],      6,  6,  (exp(1) - 1)^2;
    'Asymetryczna: x^4*y^2 (n~=m)',  @(x,y) (x.^4).*(y.^2),               [-1, 2, 0, 1],     4,  1,  11/5
    };

num_tests = size(tests, 1);

%% Prealokacja tablic na wyniki
Nazwa       = strings(num_tests, 1);
N_podprz    = zeros(num_tests, 1);
M_podprz    = zeros(num_tests, 1);
Dokladna    = zeros(num_tests, 1);
Przyblizona = zeros(num_tests, 1);
Blad_bezwzg = zeros(num_tests, 1);
Blad_wzgl   = zeros(num_tests, 1);

%% Obliczenia i błędy
for k = 1:num_tests
    Nazwa(k) = tests{k, 1};
    f        = tests{k, 2};
    dom      = tests{k, 3};
    n        = tests{k, 4};
    m        = tests{k, 5};
    I_exact  = tests{k, 6};

    I_approx = simpson2d(f, dom(1), dom(2), dom(3), dom(4), n, m);

    N_podprz(k)    = n;
    M_podprz(k)    = m;
    Dokladna(k)    = I_exact;
    Przyblizona(k) = I_approx;
    Blad_bezwzg(k) = abs(I_approx - I_exact);
    Blad_wzgl(k)   = Blad_bezwzg(k) / abs(I_exact);
end

%% Tabela wyników
wyniki = table(Nazwa, N_podprz, M_podprz, Dokladna, Przyblizona, Blad_bezwzg, Blad_wzgl, ...
    'VariableNames', {'Przypadek', 'n', 'm', 'Dokladna', ...
    'Simpson2d', 'Blad_bezwzgledny', 'Blad_wzgledny'});

fprintf('Testy poprawności:\n\n');
disp(wyniki);
