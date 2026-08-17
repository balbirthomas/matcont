X0=[1.8609653;25.678306;0.010838258;0.094707061];
P0=[0.1631021;1250;0.046875;20;1.104;0.001;0.71643356;0.1175;0.5];
P0(7)=0.7167;
hls=feval(@SteLar);
options=odeset('RelTol',1e-8);
%options = odeset('Jacobian',hls(3),'JacobianP',hls(4),'Hessians',hls(5),'HessiansP',hls(6));
[t,y]=ode45(hls{2},[0,3000],X0,options,0.1631021,1250,0.046875,20,1.104,0.001,0.7167,0.1175,0.5);
size(t)
size(y)
% Upper bound clamped to size(t,1): the hardcoded 339000 assumed
% MATLAB's exact adaptive step count for this integration: a different
% (but equally valid) adaptive ODE solver implementation will not
% generally produce the exact same number of steps for the same
% tolerances. Octave's own ode45 here actually returns 337753 points.
plot(t(100000:min(339000,size(t,1))),y(100000:min(339000,size(t,1)),2));
'press any key'
pause
plot(y(100000:min(339000,size(t,1)),3),y(100000:min(339000,size(t,1)),2));