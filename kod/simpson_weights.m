% Autor: Kamil Porębski
%
% Funkcja zwraca węzły i wagi na przedziale [a, b] podzielonym na 2*n równych części.
%
% Wejście:
%   a - początek przedziału
%   b - koniec przedziału
%   n - liczba podziałów, daje to 2*n + 1 węzłów
%
% Wyjście:
%   x - wektor kolumnowy węzłów
%   w - wektor kolumnowy wag

function [x, w] = simpson_weights(a, b, n)
%% Sprawdzenie danych
if ~isscalar(a) || ~isnumeric(a) || ~isfinite(a) || ...
        ~isscalar(b) || ~isnumeric(b) || ~isfinite(b)
    error('a i b muszą być skończonymi liczbami.');
end
if ~isscalar(n) || ~isnumeric(n) || n < 1 || floor(n) ~= n
    error('n musi być dodatnią liczbą całkowitą.');
end

%% Krok i węzły
num_nodes = 2 * n + 1;
h = (b - a) / (2 * n);
x = linspace(a, b, num_nodes).';

%% Wektor wag
w = ones(num_nodes, 1);
w(2:2:end-1) = 4;
w(3:2:end-2) = 2;
w = (h / 3) * w;
end
