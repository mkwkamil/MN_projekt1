% Autor: Kamil Porębski
%
% Przybliża całkę funkcji f(x, y) na prostokącie [a, b] x [c, d].
% Stosuje złożony wzór Simpsona po x (2*n części) i po y (2*m części).
%
% Wejście:
%   f    - funkcja podcałkowa f(x, y)
%   a, b - granice całkowania po x
%   c, d - granice całkowania po y
%   n, m - liczba podziałów po x i po y
%
% Wyjście:
%   I    - przybliżona wartość całki

function I = simpson2d(f, a, b, c, d, n, m)
%% Sprawdzenie danych
if ~isa(f, 'function_handle')
    error('f musi być funkcją, np. @(x,y) x.^2 + y.^2.');
end

%% Węzły i wagi 1D
[x, wx] = simpson_weights(a, b, n);
[y, wy] = simpson_weights(c, d, m);

%% Siatka i wartości funkcji
[X, Y] = meshgrid(x, y);
F = f(X, Y);

% Jeśli f jest stała (np. @(x,y) 5), zwraca skalar - rozszerzamy do rozmiaru siatki
if isscalar(F)
    F = repmat(F, size(X));
end

%% Wynik całki
I = wy.' * F * wx;
end
