%% machine d'Atewood : 
clear all

% Constante
g = 9.81 ;
mu = 1.1185 ;

yi(1) = 1;
yi(2) = 0 ;
yi(3) = 90*(pi/180);
yi(4) = 0 ;

t = linspace (0,0.01,20) ;
[t,y]=ode45(@(t,y) function1(t,y,g,mu),t,[yi(1) yi(2) yi(3) yi(4)]);

%% final plot

figure
m = y(:,1).*sin(y(:,3)) ;
n = -y(:,1).*cos(y(:,3)) ;
plot(m,n)
