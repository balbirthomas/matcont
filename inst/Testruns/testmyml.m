clear all
global x v s h f opt

% OPTIONS must be a real (even if all-default) struct, not bare [], when
% ode45 is called with trailing extra parameters (30,10 below): Octave's
% ode45 treats a non-struct 4th argument as itself one of the extra
% parameters (only checks isstruct(), doesn't special-case empty arrays
% the way MATLAB's classic ode45 does), so a literal [] here would be
% forwarded into MyML's fun_eval as an extra argument, breaking its
% (t,kmrgd,Inp,V3) signature.
OPTIONS = odeset();
hls = MyML;
[t,y] = ode45(hls{2},[0 1000],[0 0],OPTIONS,30,10);
x0 = y(end,:)';

opt=contset;opt=contset(opt,'Singularities',1);
opt = contset(opt,'MaxStepsize',10);
opt=contset(opt,'MaxNumpoints',2500);
[x1,v1]=init_EP_EP(@MyML,x0,[30;6],[1]);
disp('>> [x,v,s,h,f]=cont(@equilibrium,x0,[],opt);');
[x,v,s,h,f]=cont(@equilibrium,x1,[],opt);

x1=x(1:2,s(5).index);p=[x(end,s(5).index);6];
[x0,v0]=init_H_LC(@MyML,x1,p,[1],1e-6,40,4);
opt = contset(opt,'MaxNumPoints',500);
opt = contset(opt,'Multipliers',0);
opt = contset(opt,'Adapt',1);
opt = contset(opt,'MaxStepsize',5);
opt = contset(opt,'FunTolerance',1e-6);
opt = contset(opt,'VarTolerance',1e-6);
disp('>> [xlc,vlc,slc,hlc,flc]=cont(@limitcycle,x0,v0,opt);');
[xlc,vlc,slc,hlc,flc]=cont(@limitcycle,x0,v0,opt);

xn=xlc(1:end-2,end);
pn=[xlc(end,end);6];
[xh,vh]=init_LC_Hom(@MyML,xn,slc(end),pn,[1,2],40,4,[0,1,1],slc(end).data.T/2,0.01,0.01);
opt = contset(opt,'MaxStepsize',1);
opt = contset(opt,'MaxNumPoints',20);
opt = contset(opt,'Adapt',0);
disp('>> [xhom,vhom,shom,hhom,fhom]=cont(@homoclinic,xh,vh,opt);');
[xhom,vhom,shom,hhom,fhom]=cont(@homoclinic,xh,vh,opt);