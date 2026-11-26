% Autor: Kamil Porębski
%
% Liczy całkę podwójną kwadraturą Simpsona, ale przez pętle.
% Wersja bez wektoryzacji na prostokącie [a, b] x [c, d].
% Służy tylko do porównania czasu działania z funkcją simpson2d.
%
% Wejście:
%   f    - funkcja podcałkowa f(x, y)
%   a, b - granice całkowania po x
%   c, d - granice całkowania po y
%   n, m - liczba podziałów po x i po y
%
% Wyjście:
%   I    - przybliżona wartość całki

function I = simpson2d_loop(f, a, b, c, d, n, m)
%% Węzły i wagi 1D
[x, wx] = simpson_weights(a, b, n);
[y, wy] = simpson_weights(c, d, m);

%% Sumowanie w pętlach
I = 0;
nx = length(x);
ny = length(y);

for j = 1:ny
    for i = 1:nx
        I = I + wy(j) * wx(i) * f(x(i), y(j));
    end
end
end
