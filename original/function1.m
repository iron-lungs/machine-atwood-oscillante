function dy=function1(t,y,g,mu)

dy(1) = y(2) ;
dy(2) = (g.*(cos(y(3))-mu)+y(1).*(y(4)).^2)./(1+mu) ;
dy(3) = y(4) ;
dy(4) = -(2.*y(2).*y(4)+g.*sin(y(3)))./y(1) ;
dy = dy' ;


end