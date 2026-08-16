X0=[1.8609653;25.678306;0.010838258;0.094707061];
P0=[0.1631021;1250;0.046875;20;1.104;0.001;0.71643356;0.1175;0.5];
P0(7)=0.7167;
hls=feval(@SteLar);
options=odeset('RelTol',1e-8);
% Only 'Jacobian' is a real ode45 option (used for stiff-solver step
% control); 'JacobianP'/'Hessians'/'HessiansP' are MatCont-specific
% extensions meant for the continuation machinery (read via cjac/chess
% elsewhere), not for ode45 itself. MATLAB's ode45/odeset silently
% ignore unrecognized option fields; Octave's internal odemergeopts
% validates every field present against its own known-field list and
% errors on ones it doesn't recognize, so passing them through here
% breaks under Octave even though they were always no-ops for ode45.
options = odeset('Jacobian',hls(3));
[t,y]=ode45(hls{2},[0,3000],X0,options,0.1631021,1250,0.046875,20,1.104,0.001,0.7167,0.1175,0.5);
size(t)
size(y)
% See Testruns/testtimeinteg.m for why this is clamped to size(t,1).
plot(t(100000:min(325000,size(t,1))),y(100000:min(325000,size(t,1)),2));
'press any key'
pause
plot(y(100000:min(325000,size(t,1)),3),y(100000:min(325000,size(t,1)),2));