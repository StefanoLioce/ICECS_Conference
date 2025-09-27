%% Stefano Lioce - stefano.lioce@inria.fr
%
% We simulated the varactor diode SMV1408 of Skyworks on Advanced Design
% System (ADS) in a parametric sweep simulation.
% Specifically, we considered the ideal diode case (values of ciruit component given in the datasheet)
% The obtained S-parameter was saved in a touchstone file. 
% 
% In the CST environment, we simulated the radiating element proposed by OpenRIS,
% representing the varactor diode mediate lumped element -> touchstone file. 
%
% Once we have obtained the trend of the S parameter along the frequency,
% we import this data into MATLAB to  obtain a characterisation from a system point of view. 
% Having defined the RIS-assisted communication model, we define the working frequency and
% check what is the actual phase value that we can associate with the unit cell of the RIS
% and what consequences it brings to the performance of the model (SNR,
% BER, ABR). 
% After the charactierization of RIS, we fixed a work frequency to 3.5 GHz
% (center frequency in OpenRIS).
%
% NON REPEATABILITY PROBLEM OF VARACTOR DIODE
% In this script the problem of non repeatability of varactor diode is
% evaluated. Different capacitance values are associated to the diode
% varactors of different RIS unit cell. Value assignment is done randomly
% After simulations in CST with a capacitance sweep, we import the results
% in Matlab and run many simulations to get the difference in results when
% there is a miss-match between capacitance diode in all unit cells. 

close all
clear all
clc
%%
frequenza = (3:.001:4);
% Vbias-sweep
% R = 0.6 Ω, L = 0.7 nH, Cp = 0.21 pF

load("Matlab Variabili/S_Parameters_Vsweep.mat");
figure();

subplot(2,1,1),
plot(frequenza,mag2db(abs(SparamsV(:,1))),'LineStyle','-','LineWidth',3);hold on;
for ii = 2:size(SparamsV,2)
     plot(frequenza,mag2db(abs(SparamsV(:,ii))),'LineStyle','-','LineWidth',3);
end
axis tight;
xlabel('Frequency [GHz]','Interpreter','latex'), ylabel('$\mathrm{S_{11}}$ magnitude [dB]','Interpreter','latex');
legend('0V','5V','10V','15V','20V','Fontsize',18,'Location','best','Interpreter','latex');
%title('Magnitude S11 vs Vbias','Fontsize',18); hold off;
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

subplot(2,1,2), 
plot(frequenza,rad2deg(angle(SparamsV(:,1))),'LineStyle','-','LineWidth',3);hold on;
for ii = 2:size(SparamsV,2)
    plot(frequenza,(rad2deg(angle(SparamsV(:,ii)))),'LineStyle','-','LineWidth',3);
end
axis tight;
xlabel('Frequency [GHz]','Interpreter','latex'), ylabel('$\mathrm{S_{11}}$ phase [$\mathrm{^\circ}$]','Interpreter','latex');
legend('0V','5V','10V','15V','20V','Fontsize',18,'Location','best','Interpreter','latex');
%title('Phase S11 vs Vbias','Fontsize',18); hold off;
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

%%
% 64 | 256 | 1024
c = physconst('LightSpeed'); % light speed
Frequency = 3.5e9;% 3.379e9; % frequenza(Idx_workFrequency)*10^9; %[GHz] - antenna element resonance frequncy 

n = 6; % multiplo di 2
N_ele = 2.^n; % sqrt of number of elemets - even number

TX_loc = [5, 1, 3]; % receiver position
RX_loc = [5, 6, 3]; % transmitter position
RIS_loc = [0, 2, 2]; % RIS position
%%
% In questa sezione determiniamo i reali valori di fase che possiamo
% associare agli elementi della RIS sulla base della frequenza di lavoro

[~, idx] = min(abs(frequenza - Frequency/1e9));
RealWorkFrequency = frequenza(idx)*1e9;
Condition = [sprintf('Frequency = %.2f[GHz]',Frequency/1e9); {'Ideal 0.21 pF/0.7 nH/0.6 Ohm'}];

PhaseValue = rad2deg(angle(SparamsV(idx,:))); ModValue = mag2db(abs(SparamsV(idx,:)));

space1 = {'Phase [°] | Magnitude [dB]'};
space = {'   '};
Vbias_0V =  [space1; strcat(num2str(PhaseValue(1)),{' | '}, num2str(ModValue(1)))];
Vbias_5V =  [space1; strcat(num2str(PhaseValue(2)),{' | '}, num2str(ModValue(2)))];
Vbias_10V = [space1; strcat(num2str(PhaseValue(3)),{' | '}, num2str(ModValue(3)))];
Vbias_15V = [space1; strcat(num2str(PhaseValue(4)),{' | '}, num2str(ModValue(4)))];
Vbias_20V = [space1; strcat(num2str(PhaseValue(5)),{' | '}, num2str(ModValue(5)))];

Table1 = table(Condition,Vbias_0V,Vbias_5V,Vbias_10V,Vbias_15V,Vbias_20V);
disp(Table1);

%% Selection of bias voltage to obtain a phase variation of 180° between ON and OFF state

PhaseDiff = zeros(length(PhaseValue));
for ii=1:length(PhaseValue)
    for jj = ii+1:length(PhaseValue)
        PhaseDiff(ii,jj) = PhaseValue(jj)-PhaseValue(ii);
        if PhaseDiff(ii,jj)<0
            PhaseDiff(ii,jj) = PhaseDiff(ii,jj) + 360;
        end
    end
end

PhaseDiff = abs(180-PhaseDiff);

% [minValue, linearIndex] = min(PhaseDiff(:));
% [row, col] = ind2sub(size(PhaseDiff), linearIndex);
row = 1; [ ~ ,col] = min(PhaseDiff(1,:));
%row = 1; col = 4;
% row corresponds to OFF state, while col correspons to ON state
PhaseRIS = [PhaseValue(row) PhaseValue(col)];
[Phase_min, ii_min] = min(abs(PhaseRIS));
[Phase_max, ii_max] = max(abs(PhaseRIS));
if row == ii_min
    disp(['Phase at ',num2str((row-1)*5), 'V  = ', num2str(PhaseRIS(ii_min)),'°']);
    disp(['Phase at ',num2str((col-1)*5), 'V  = ', num2str(PhaseRIS(ii_max)),'°']);
else
    disp(['Phase at ',num2str((col-1)*5), 'V  = ', num2str(PhaseRIS(ii_min)),'°']);
    disp(['Phase at ',num2str((row-1)*5), 'V  = ', num2str(PhaseRIS(ii_max)),'°']);
    col_temp = row;
    row = col;
    col = col_temp;
end

disp(['Phase difference between two states = ',num2str(PhaseRIS(ii_max)-PhaseRIS(ii_min)),'°']);
%%
lambda = c/RealWorkFrequency; % wavelength
k0 = 2*pi/lambda;             % wave number
dx = lambda/2;                % spacing along x-direction
dy = lambda/2;                % spacing along y-direction
%%
% NLOS Parameters
% n_NLOS=3.19;          % Path Loss Exponent (Indoor Office NLOS)
% sigma_NLOS=0;%abs(randn*8.29);      % Shadow Fading Term (dB) (Indoor Office NLOS)
% b_NLOS=0.06;          % Path Loss Parameter (Indoor Office NLOS)
f0=24.2e9;            % Path Loss Parameter (GHz) (Indoor Office NLOS)

% LOS Parameters
n_LOS=1.73;           % Path Loss Exponent (Indoor Office LOS)
sigma_LOS=0;%abs(randn*3.02);       % Shadow Fading Term (dB) (Indoor Office LOS)
b_LOS=0;              % Path Loss Parameter (Indoor Office NLOS)

%%
% Generalized Element Radiation Pattern 
q=0.285;
Gain=pi;

%%
% Poisson distribution for cluster generation
lambda_p = 1.8; %Value referred to 28 GHz

% Phase variation
Phi_var = exp(1i*0);

d_T_RIS = norm(TX_loc-RIS_loc);
%RIS arrival angles
I_phi=sign(TX_loc(2)-RIS_loc(2));
phi_T_RIS_LOS  = I_phi* atand ( abs(RIS_loc(2)-TX_loc(2)) / abs(RIS_loc(1)-TX_loc(1)));
I_theta=sign(TX_loc(3)-RIS_loc(3));
theta_T_RIS_LOS=I_theta * asind ( abs (RIS_loc(3)-TX_loc(3))/d_T_RIS);

% Tx departure angles
I_phi_Tx=sign(TX_loc(2)-RIS_loc(2));
phi_Tx_LOS = I_phi_Tx* atand ( abs(RIS_loc(2)-TX_loc(2))/abs(RIS_loc(1)-TX_loc(1)));
I_theta_Tx=sign(RIS_loc(3)-TX_loc(3));
theta_Tx_LOS=I_theta_Tx * asind (abs(RIS_loc(3)-TX_loc(3))/d_T_RIS);

%% Tx-RIS
% Array Response Calculation (LOS) of RIS towards Tx
array_RIS_LOS=zeros(1,N_ele);
array_RIS1_LOS=zeros(1,N_ele);
counter3=1;
for x=0:sqrt(N_ele)-1
    for y=0:sqrt(N_ele)-1
        Angle(counter3)=k0*dy*(x*sind(theta_T_RIS_LOS) + y*sind(phi_T_RIS_LOS)*cosd(theta_T_RIS_LOS));
        while Angle(counter3)>2*pi
            Angle(counter3) = Angle(counter3)-2*pi;
        end

        while Angle(counter3)<-2*pi
            Angle(counter3) = Angle(counter3)+2*pi;
        end
        
        array_RIS_LOS(counter3) = exp(1i*Angle(counter3));
        counter3=counter3+1;
    end
end

% path loss between Tx-RIS
L_dB_LOS=-20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_T_RIS) - randn*sigma_LOS;
L_LOS=10^(L_dB_LOS/10);
%channel Tx-RIS
h=sqrt(L_LOS)*transpose(array_RIS_LOS)*sqrt(Gain*(cosd(theta_T_RIS_LOS).*cosd(phi_T_RIS_LOS))^(2*q))*exp(1i*2*pi*d_T_RIS/c)*Phi_var;

%% RIS-Rx
% Calculate Departure Angles Considering RIS and Rx Coordinates
d_RIS_R=norm(RIS_loc-RX_loc);
% Elevation Departure Angle
I_theta=sign(RX_loc(3)-RIS_loc(3));
theta_Rx_RIS=I_theta * asind( abs(RX_loc(3)-RIS_loc(3))/d_RIS_R ); % AoD of RIS

% Azimuth Departure Angle
I_phi=sign(RX_loc(2)-RIS_loc(2));
phi_Rx_RIS=I_phi * atand( abs(RX_loc(2)-RIS_loc(2))/abs(RX_loc(1)-RIS_loc(1)));

%Array Response of the RIS towards Rx
array_2=zeros(1,N_ele);
counter3=1;
for x=0:sqrt(N_ele)-1
    for y=0:sqrt(N_ele)-1
        Angle(counter3)=k0*dy*(x*sind(theta_Rx_RIS) + y*sind(phi_Rx_RIS)*cosd(theta_Rx_RIS));

        while Angle(counter3)>2*pi
            Angle(counter3) = Angle(counter3)-2*pi;
        end

        while Angle(counter3)<-2*pi
            Angle(counter3) = Angle(counter3)+2*pi;
        end
        
        array_2(counter3) = exp(1i*Angle(counter3));

        counter3=counter3+1;
    end
end
%path loss RIS-Rx
L_dB_LOS_2=-20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_RIS_R)- randn*sigma_LOS;
L_LOS_2=10^(L_dB_LOS_2/10);
% Generate g (Pure LOS)
g=sqrt(L_LOS_2)*sqrt(Gain*(cosd(theta_Rx_RIS).*cosd(phi_Rx_RIS))^(2*q))*transpose(array_2)*exp(1i*2*pi*d_RIS_R/c)*Phi_var;

%% Tx-Rx without RIS
[permittivity,conductivity] = buildingMaterialPermittivity("brick",RealWorkFrequency);
epsilon0 = 8.854187817*10^-12;
mi0 = 4*pi*10^-7;
Z1 = sqrt(mi0/epsilon0);
Z2 = sqrt(mi0/epsilon0*permittivity);
Gamma_Wall = (Z2-Z1)/(Z2+Z1);
Attenuation_Wall = -20*log10(abs(Gamma_Wall));

% Generation of h_SISO
RX_loc(1) = -RX_loc(1);
d_T_R=norm(TX_loc-RX_loc);
[x_wall, y_wall, z_wall] = Points_distance(RX_loc,TX_loc);
d_T_Wall = norm(TX_loc-[x_wall y_wall z_wall]);
d_Wall_R = norm([x_wall y_wall z_wall]-RX_loc);
%pathloss Tx-Rx
% L_SISO_LOS_dB = -120+ 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_T_Wall*d_Wall_R)- Attenuation_Wall- randn*sigma_LOS; %link budget 2-rays
% L_SISO_LOS = 10^(L_SISO_LOS_dB/10);
L_SISO_NLOS_dB = -20*log10(4*pi/lambda)-20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_T_Wall)-10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_Wall_R)- Attenuation_Wall- randn*sigma_LOS;
L_SISO_NLOS = 10^(L_SISO_NLOS_dB/10);

array_Tx_SISO=1;
array_Rx_SISO = 1;

h_SISO= sqrt(L_SISO_NLOS)*transpose(array_Rx_SISO)*array_Tx_SISO*exp(1i*2*pi*d_T_R/c)*Phi_var;

%% Response of RIS
% To validate the experiment, it is necessary to run the code multiple
% times (nSim)
nSim = 1e3; 

%Linear Polarization
% In this section we associate a random value of capacity to unit cells
load("PAPERS/Extended LASCAS work/Sparam_Cvariation.mat"); % variable name = CST_results

%Circular Polarization
% load("PAPERS/Extended LASCAS work/Sparameters_CircularPolarization.mat"); % variable name = CST_results
% CST_results = S_NonRep;

% Vbias | C variation
% 0V  -> 3.88pF : 0.02 pF : 4.28 pF
% 5V  -> 1.52pF : 0.02 pF : 1.92 pF
% 10V -> 1.08pF : 0.02 pF : 1.48 pF
% 15V -> 0.90pF : 0.02 pF : 1.30 pF
% 20V -> 0.81pF : 0.02 pF : 1.21 pF
C_vertical = [0.81:0.02:1.21 0.90:0.02:1.48 1.52:0.02:1.92 3.88:0.02:4.28].*1e-12;
C_horizontal = (3.88:0.02:4.28).*1e-12;
C.C_0V  = (3.88:0.02:4.28).*1e-12;
C.C_5V  = (1.52:0.02:1.92).*1e-12;
C.C_10V = (1.08:0.02:1.48).*1e-12;
C.C_15V = (0.90:0.02:1.30).*1e-12;
C.C_20V = (0.81:0.02:1.21).*1e-12;
NumVbias = 5;
Vbias = (0:5:20);

%%

counter2 = 1;
Theta = zeros(N_ele);
Thetaq = zeros(N_ele);
Thetaq_real = zeros(N_ele);
for x=0:sqrt(N_ele)-1
    for y=0:sqrt(N_ele)-1
        %continuous phase values
        Angle_RIS(counter2) = k0*dy*(x*(sind(theta_T_RIS_LOS)+sind(theta_Rx_RIS)) + ...
            y*(sind(phi_T_RIS_LOS)*cosd(theta_T_RIS_LOS)+ sind(phi_Rx_RIS)*cosd(theta_Rx_RIS)));

        while Angle_RIS(counter2)>2*pi
            Angle_RIS(counter2) = Angle_RIS(counter2)-2*pi;
        end

        while Angle_RIS(counter2)<0
            Angle_RIS(counter2) = Angle_RIS(counter2)+2*pi;
        end

        % 1-bit quantized phase values
        if Angle_RIS(counter2)<=pi/2 || Angle_RIS(counter2) >=3/2*pi
            Angle_RISq(counter2) = 0;
            Angle_RISq_real(counter2) = ((db2mag(ModValue(row))).^2)*exp(-1i*deg2rad(PhaseValue(row)));

        else
            Angle_RISq(counter2) = pi;
            Angle_RISq_real(counter2) = ((db2mag(ModValue(col))).^2)*exp(-1i*deg2rad(PhaseValue(col)));

        end

        Theta(counter2,counter2)=exp(-1i*Angle_RIS(counter2));
        Thetaq(counter2,counter2)=exp(-1i*Angle_RISq(counter2));
        Thetaq_real(counter2,counter2)=Angle_RISq_real(counter2);

        counter2=counter2+1;
    end
end
%%
for ii = 1:nSim
    for counter3 = 1:N_ele
        CapacVert(counter3) = randi([1,21]);
        CapacHoriz(counter3) = randi([1,21]);

        % 1-bit quantized phase values
        if Angle_RIS(counter3)<=pi/2 || Angle_RIS(counter3) >=3/2*pi
            VariableName{counter3} = sprintf('C_%dV',Vbias(row));
            CapacitanceValue(counter3) = C.(VariableName{counter3})(CapacVert(counter3));
            CapacitVerticalIdx(counter3) = find(C_vertical == CapacitanceValue(counter3));
            Sparams_Cvariation(counter3) = CST_results((CapacitVerticalIdx(counter3)-1)*21+CapacHoriz(counter3),idx);
            Angle_RISq_Cvariation(counter3) = ((abs(Sparams_Cvariation(counter3))).^2)*exp(-1i*angle(Sparams_Cvariation(counter3)));
        else
            VariableName{counter3} = sprintf('C_%dV',Vbias(col));
            CapacitanceValue(counter3) = C.(VariableName{counter3})(CapacVert(counter3));
            CapacitVerticalIdx(counter3) = find(C_vertical == CapacitanceValue(counter3));
            Sparams_Cvariation(counter3) = CST_results((CapacitVerticalIdx(counter3)-1)*21+CapacHoriz(counter3),idx);
            Angle_RISq_Cvariation(counter3) = ((abs(Sparams_Cvariation(counter3))).^2)*exp(-1i*(angle(Sparams_Cvariation(counter3))));
        end

        Thetaq_Cvariation(counter3,counter3) = Angle_RISq_Cvariation(counter3);
    end
    RISphase(ii).Theta_Cvariation = Thetaq_Cvariation;
end

%% Channel Tx-RIS-Rx
Tt_Channel_SISO = 20*log10(abs(h_SISO));
Npoints_Power = 21;
tx_power_dBm_real =  linspace(0,20,Npoints_Power);
Tot_Channel = transpose(g)*Theta*h; %continuous phase valuse of RIS
Tot_Channel_q = transpose(g)*Thetaq*h; %1 bit quantized phase values
Tot_Channel_q_real = transpose(g)*Thetaq_real*h; %real 1 bit quantized phase values

Tt_Channel = 20*log10(abs(Tot_Channel));
Tt_Channel_q = 20*log10(abs(Tot_Channel_q));
Tt_Channel_q_real = 20*log10(abs(Tot_Channel_q_real));
for y = 1:Npoints_Power
    Prx(y,:) = tx_power_dBm_real(y)+ Tt_Channel;
    Prx_q(y,:) = tx_power_dBm_real(y) + Tt_Channel_q;
    Prx_q_real(y,:) = tx_power_dBm_real(y) + Tt_Channel_q_real;
    Prx_SISO(y,:) = tx_power_dBm_real(y) + Tt_Channel_SISO;
end

for ii= 1:nSim
    clear Tot_Channel_q_Cvariation
    Tot_Channel_q_Cvariation = transpose(g)*RISphase(ii).Theta_Cvariation*h; %real 1 bit quantized phase values

    %power of the channels
    Tt_Channel_q_Cvariation = 20*log10(abs(Tot_Channel_q_Cvariation));

    %received power
    for y = 1:Npoints_Power
        Prx_q_Cvariation(y,:) = tx_power_dBm_real(y) + Tt_Channel_q_Cvariation;
    end
    RISchannel(ii).Cvariation = Tot_Channel_q_Cvariation;
end
%% SNR
Pn = -80;
for y = 1:Npoints_Power
    SNR(y,:) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel).^2))-Pn;
    SNR_q(y,:) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel_q).^2))-Pn;
    SNR_q_real(y,:) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel_q_real).^2))-Pn;
    SNR_SISO(y,:) = tx_power_dBm_real(y)+(10*log10(abs(h_SISO).^2))-Pn;

    R_SISO(y,:) = (((log2(1+10.^(SNR_SISO(y,:)./10)))));
    R(y,:) = (((log2(1+10.^(SNR(y,:)./10)))));
    R_q(y,:) = (((log2(1+10.^(SNR_q(y,:)./10)))));
    R_q_real(y,:) = (((log2(1+10.^(SNR_q_real(y,:)./10)))));
end
%%
ABR_results = [transpose(R_SISO); transpose(R); transpose(R_q); transpose(R_q_real)];
SNR_results= [transpose(SNR_SISO); transpose(SNR); transpose(SNR_q); transpose(SNR_q_real)];

for ii = 1:size(SNR_results,1)
    clear SNR_negative
    SNR_negative = find(SNR_results(ii,:)<0);
    if ~isempty(SNR_negative)
        idx_null = SNR_negative(end);
        ABR_results(ii,1:idx_null) = 0;
    end
end
%%
for kk=1:nSim
    clear SNR_q_Cvariation R_q_Cvariation SNR_negative
    for y = 1:Npoints_Power
        SNR_q_Cvariation(y,:) = tx_power_dBm_real(y)+(10*log10(abs(RISchannel(kk).Cvariation).^2))-Pn;
    end
    for y = 1:Npoints_Power
        R_q_Cvariation(y,:) = (((log2(1+10.^(SNR_q_Cvariation(y,:)./10)))));
    end

    SNR_negative = find(SNR_q_Cvariation(:)<0);
    if ~isempty(SNR_negative)
        idx_null = SNR_negative(end);
        R_q_Cvariation(1:idx_null) = 0;
    end

    Performance(kk).ABR = R_q_Cvariation;
    Performance(kk).SNR = SNR_q_Cvariation;
end

%%
save('Performance64.mat', 'Performance');
%%
% Voglio mostrare i dati statistici dei risultati. In questo modo ottengo
% delle matrici, in cui le righe rappresentano il numero di simulazioni e
% le colonne il numero di punti di potenza in trasmissione simulati. Per
% ogni colonna posso così applicare media e varianza. 
for jj = 1:Npoints_Power
    for ii = 1:nSim
        ABRvariation(ii,jj) = Performance(ii).ABR(jj);
        SNRvariation(ii,jj) = Performance(ii).SNR(jj);
    end
end

% Differenza valore medio dal valore nominale
ABRmean = mean(ABRvariation,1)-ABR_results(4,:);
SNRmean = mean(SNRvariation,1)-SNR_results(4,:);

% Varianza rispetto al valore nominale
for jj = 1:Npoints_Power
    ABRvar(jj) = mean((ABRvariation(:,jj)-ABR_results(4,jj)).^2);
    SNRvar(jj) = mean((SNRvariation(:,jj)-SNR_results(4,jj)).^2);
end
%%
[min_val, idx_min] = min(SNRvariation(:,1));
[max_val, idx_max] = max(SNRvariation(:,1));

%%
figure();
plot(tx_power_dBm_real,ABRvariation(idx_min,:),'LineWidth',1,'LineStyle','--');
hold on
plot(tx_power_dBm_real,mean(ABRvariation,1),'LineWidth',1);
plot(tx_power_dBm_real,ABR_results(4,:),'LineWidth',5);
plot(tx_power_dBm_real,ABRvariation(idx_max,:),'LineWidth',1,'LineStyle','-.'); hold off;

axis tight;
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
ylabel('ABR [bits/s/Hz]','Interpreter','latex');
%title('Mean value','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
legend('min','mean','nominal','max');
% figure(); 
% subplot(1,2,1);
% plot(tx_power_dBm_real,ABRmean,'LineWidth',3);
% axis tight;
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
% ylabel('Mean value [bits/s/Hz]','Interpreter','latex');
% title('Mean value','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% subplot(1,2,2);
% plot(tx_power_dBm_real,ABRvar,'LineWidth',3);
% axis tight;
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
% ylabel('Variance value [bits/s/Hz]','Interpreter','latex');
% title('Variance value','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% sgtitle('Achievable Bit Rate','Interpreter','latex');

% figure(); 
% subplot(1,2,1);
% plot(tx_power_dBm_real,SNRmean,'LineWidth',3);
% axis tight;
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
% ylabel('Mean value [dB]','Interpreter','latex');
% title('Mean value','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% subplot(1,2,2);
% plot(tx_power_dBm_real,SNRvar,'LineWidth',3);
% axis tight;
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
% ylabel('Variance value [dB]','Interpreter','latex');
% title('Variance value','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% sgtitle('Signal Noise Ratio','Interpreter','latex');

figure(); 
%subplot(1,2,1);
plot(tx_power_dBm_real,SNRvariation(idx_min,:),'LineWidth',1,'LineStyle','--');
hold on
plot(tx_power_dBm_real,mean(SNRvariation,1),'LineWidth',1);
plot(tx_power_dBm_real,SNR_results(4,:),'LineWidth',5);
plot(tx_power_dBm_real,SNRvariation(idx_max,:),'LineWidth',1,'LineStyle','-.');

axis tight;
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
ylabel('SNR [dB]','Interpreter','latex');
%title('Mean value','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
legend('min','mean','nominal','max');

% subplot(1,2,2);
% plot(tx_power_dBm_real,SNRvar,'LineWidth',3);
% axis tight;
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex');
% ylabel('Variance value [dB]','Interpreter','latex');
% title('Variance value','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% sgtitle('Signal Noise Ratio','Interpreter','latex');

%% 
% Voglio valutare in che modo cambia il diagramma di radiazione tra l0o
% scenario reale e lo scenario peggiore di quantizzazione

psiTx = zeros(N_ele); % inizialization of phase matrix Tx-RIS
z = (0:sqrt(N_ele)-1) * dx; % position of antenna element in z-direction [m]
y = (0:sqrt(N_ele)-1) * dx; % position of antenna element in y-direction [m]
for n = 1:sqrt(N_ele)
    for m = 1:sqrt(N_ele)
        psiTx(n, m) = k0 * (z(n) * sind(theta_T_RIS_LOS) + y(m) * cosd(theta_T_RIS_LOS) * sind(phi_T_RIS_LOS));
        
        psiTx(n,m) = mod(psiTx(n,m), 2*pi);
        while psiTx(n,m)<0
            psiTx(n,m) = psiTx(n,m)+2*pi;
        end
        while psiTx(n,m)>2*pi
            psiTx(n,m) = psiTx(n,m)-2*pi;
        end
    end
end

% Amplitudini degli elementi
I = ones(N_ele);
theta = linspace(-90, 90, 1e3); % elevation simulated angles [°]
phi = linspace(-90, 90, 1e3); %azimuth simulated angles [°]

[Phi,Theta] = meshgrid(phi,theta); % grid of simulated point in space [°]
% Array Factor (AF)
AF = zeros(size(Theta)); AFq = zeros(size(Theta)); AFqq = zeros(size(Theta)); 
AF_noTaper = zeros(size(Theta)); AFqReal = zeros(size(Theta));
AF_min = zeros(size(Theta));
AF_max = zeros(size(Theta));

counter2 = 1;
for m = 1:sqrt(N_ele)
    for n = 1:sqrt(N_ele)
        AF = AF + I(m, n) * exp(1j * (k0 * (z(m) * sind(Theta) + y(n) * cosd(Theta) .* sind(Phi)) - Angle_RIS(counter2) + psiTx(m, n))) ;
        AFq = AFq + I(m, n) * exp(1j * (k0 * (z(m) * sind(Theta) + y(n) * cosd(Theta) .* sind(Phi)) - Angle_RISq(counter2) + psiTx(m, n))) ;
        AFqReal = AFqReal + Angle_RISq_real(counter2).*I(m, n) * exp(1j * (k0 * (z(m) * sind(Theta) + y(n) * cosd(Theta) .* sind(Phi)) + psiTx(m, n))) ;
        AF_min = AF_min + RISphase(idx_min).Theta_Cvariation(counter2,counter2).*I(m, n) * exp(1j * (k0 * (z(m) * sind(Theta) + y(n) * cosd(Theta) .* sind(Phi)) + psiTx(m, n))) ;
        AF_max = AF_max + RISphase(idx_max).Theta_Cvariation(counter2,counter2).*I(m, n) * exp(1j * (k0 * (z(m) * sind(Theta) + y(n) * cosd(Theta) .* sind(Phi)) + psiTx(m, n))) ;

        AF_noTaper = AF_noTaper +I(m,n) * exp(1j * k0 * (z(m) * sind(Theta) + y(n) * cosd(Theta) .* sind(Phi)));
        counter2 = counter2 +1;
    end
end

% Modulo dell'AF
AF_noTaper_mag = abs(AF_noTaper)./(max(max(abs(AF_noTaper))));
AF_magnitude = abs(AF)./(max(max(abs(AF_noTaper)))); AFq_magnitude = abs(AFq)./(max(max(abs(AF_noTaper))));
AFmin_magnitude = abs(AF_min)./(max(max(abs(AF_noTaper))));
AFmax_magnitude = abs(AF_max)./(max(max(abs(AF_noTaper))));

AFqReal_magnitude = abs(AFqReal)./(max(max(abs(AF_noTaper))));

figure;
mesh(theta,phi,AF_magnitude'); title('Continuous');
ylabel('$\phi$ [$^\circ$]','Interpreter','latex'); xlabel('$\theta$ [$^\circ$]','Interpreter','latex'); zlabel('AF Magnitude','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
axis([-90 90 -90 90]); xticks([-90,-45,0,45,90]); yticks([-90,-45,0,45,90]);

figure;
mesh(theta,phi,AFq_magnitude'); title('Quantized');
ylabel('$\phi$ [$^\circ$]','Interpreter','latex'); xlabel('$\theta$ [$^\circ$]','Interpreter','latex'); zlabel('AF Magnitude','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
axis([-90 90 -90 90]); xticks([-90,-45,0,45,90]); yticks([-90,-45,0,45,90]);

figure;
mesh(theta,phi,AFqReal_magnitude'); title('RealQuantized');
ylabel('$\phi$ [$^\circ$]','Interpreter','latex'); xlabel('$\theta$ [$^\circ$]','Interpreter','latex'); zlabel('AF Magnitude','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
axis([-90 90 -90 90]); xticks([-90,-45,0,45,90]); yticks([-90,-45,0,45,90]);

figure;
mesh(theta,phi,AFmin_magnitude'); title('Worst-case scenario');
ylabel('$\phi$ [$^\circ$]','Interpreter','latex'); xlabel('$\theta$ [$^\circ$]','Interpreter','latex'); zlabel('AF Magnitude','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
axis([-90 90 -90 90]); xticks([-90,-45,0,45,90]); yticks([-90,-45,0,45,90]);

figure;
mesh(theta,phi,AFmax_magnitude'); title('Best-case scenario');
ylabel('$\phi$ [$^\circ$]','Interpreter','latex'); xlabel('$\theta$ [$^\circ$]','Interpreter','latex'); zlabel('AF Magnitude','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');
axis([-90 90 -90 90]); xticks([-90,-45,0,45,90]); yticks([-90,-45,0,45,90]);

%%
% figure(); 
% plot(tx_power_dBm_real,ABR_results(1,:),'LineWidth',3);
% hold on; axis tight;
% for ii = 2:size(ABR_results,1)-1
%     plot(tx_power_dBm_real,ABR_results(ii,:),'LineWidth',3);
% end
% hold off;
% %title('Achievable Bit Rate vs Transmitted power');
% legend('wRIS','cRIS','1-qRIS','s1-qRIS','Location','best','Interpreter','latex');
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% figure();
% plot(tx_power_dBm_real,R_q_real,'LineWidth',3);
% hold on; axis tight;
% plot(tx_power_dBm_real,R_q_Cvariation,'LineWidth',3);
% hold off;
% legend('s1-qRIS','$\mathrm{C_{var}}$','Location','best','Interpreter','latex');
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% figure(); 
% plot(tx_power_dBm_real,SNR_SISO,'LineWidth',3);
% hold on; axis tight;
% plot(tx_power_dBm_real,SNR,'LineWidth',3);
% plot(tx_power_dBm_real,SNR_q,'LineWidth',3);
% plot(tx_power_dBm_real,SNR_q_real,'LineWidth',3);
% hold off;
% %title('Signal noise ratio vs Transmitted power');
% legend('wRIS','cRIS','1-qRIS','s1-qRIS','Location','best','Interpreter','latex');
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% %set(gcf, 'Position', get(0, 'Screensize')); 
% 
% figure();
% plot(tx_power_dBm_real,SNR_q_real,'LineWidth',3);
% hold on; axis tight;
% plot(tx_power_dBm_real,SNR_q_Cvariation,'LineWidth',3);
% hold off;
% legend('s1-qRIS','$\mathrm{C_{var}}$','Location','best','Interpreter','latex');
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% figure();
% %subplot(1,3,1);
% plot(tx_power_dBm_real,SNR_q,'--','LineWidth',3);
% hold on, axis tight;
% plot(tx_power_dBm_real,SNR_q_real,'LineWidth',3);
% plot(tx_power_dBm_real,SNR_q_Cvariation);
% hold off;
% %title('SNR vs C variation');
% xlabel('Transmitted power [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
% legend('1 bit','s1-qRIS 0.21 pF','$\mathrm{C_{var}}$','Location','best','Interpreter','latex')
% ax = gca;
% ax.FontSize = 20;
% set(gca, 'TickLabelInterpreter', 'latex');

%% Modulation random bit-stream QAM/OFDM
M = 64;
scs = 15;
carrier = nrCarrierConfig('SubcarrierSpacing',scs);
p = 1;
nrb = carrier.NSizeGrid;
pdsch = nrPDSCHConfig('NumLayers',p,'Modulation','64QAM');
[ind,info] = nrPDSCHIndices(carrier,pdsch);
numDataBits = info.G;
cws = randi([0 1],numDataBits,1);
%save("streamBit.mat","cws");
%cws = load("streamBit.mat");
%cws = cws.cws;
sym = nrPDSCH(carrier,pdsch,cws,'OutputDataType','single');
txGrid = nrResourceGrid(carrier,p);
txGrid(ind) = sym;
initialNSlot = carrier.NSlot;
[txWaveform,Info] = nrOFDMModulate(txGrid,scs,initialNSlot);

%% Tx Bit-stream  

gridTx = nrOFDMDemodulate(txWaveform,nrb,scs,initialNSlot);
bitTx = qamdemod(gridTx,M,'OutputType','bit');
%bitTxSoft = qamdemod(gridTx,M,'OutputType','approxllr');

%% Rx signal after circular convolution between TxSignal and impulse response of channel
tx_power_real = 10.^((tx_power_dBm_real-30)/10);
for ii = 1:length(tx_power_dBm_real)
    waveform_SISO_noNoise(:,ii) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(h_SISO))); %Tx-Rx without RIS
    waveform_noNoise(:,ii) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel))); % channel Tx-RIS-Rx
    waveform_q_noNoise(:,ii) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel_q))); % channel Tx-RIS-Rx and 1-bit quantized phase
    waveform_q_real_noNoise(:,ii) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel_q_real))); % channel Tx-RIS-Rx and real 1-bit quantized phase
end
%%
for kk=1:nSim
    clear waveform_q_noNoiseCvariation
    for ii = 1:length(tx_power_dBm_real)
        waveform_q_noNoiseCvariation(:,ii) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(RISchannel(kk).Cvariation))); % channel Tx-RIS-Rx and 1-bit quantized phase
    end
    
    %WavNoNoise = [transpose(waveform_SISO_noNoise); transpose(waveform_noNoise); transpose(waveform_q_noNoise); transpose(waveform_q_real_noNoise); transpose(waveform_q_noNoiseCvariation)];
    Waveform(kk).NoNoise = waveform_q_noNoiseCvariation;
end

%%
numSimulation = 100;
for kk = 1:length(tx_power_dBm_real)
    clear BitErrorRate BitErrorRate_q BitErrorRate_q_real BitErrorRate_SISO
    for jj = 1:numSimulation
        clear waveform waveform_q waveform_q_real waveform_SISO
        waveform = awgn(waveform_noNoise(:,kk),SNR(kk),"measured");
        waveform_q = awgn(waveform_q_noNoise(:,kk),SNR_q(kk),"measured");
        waveform_q_real = awgn(waveform_q_real_noNoise(:,kk),SNR_q_real(kk),"measured");
        waveform_SISO = awgn(waveform_SISO_noNoise(:,kk),SNR_SISO(kk),"measured");

        clear gridRx gridRx_q gridRx_q_real grid_SISO
        gridRx = nrOFDMDemodulate(waveform,nrb,scs,initialNSlot);
        gridRx_q = nrOFDMDemodulate(waveform_q,nrb,scs,initialNSlot);
        gridRx_q_real = nrOFDMDemodulate(waveform_q_real,nrb,scs,initialNSlot);
        grid_SISO= nrOFDMDemodulate(waveform_SISO,nrb,scs,initialNSlot);

        clear bitRx bitRx_q bitRx_q_real bitRx_SISO
        bitRx = qamdemod(gridRx,M,'OutputType','bit');
        bitRx_q = qamdemod(gridRx_q,M,'OutputType','bit');
        bitRx_q_real = qamdemod(gridRx_q_real,M,'OutputType','bit');
        bitRx_SISO = qamdemod(grid_SISO,M,'OutputType','bit');

        clear ratio ratio_q ratio_q_real ratio_SISO
        [number,ratio] = biterr(bitTx,bitRx);
        BitErrorRate(jj) = ratio*100; %percentage of error bits
        [number_q,ratio_q] = biterr(bitTx,bitRx_q);
        BitErrorRate_q(jj) = ratio_q*100; %percentage of error bits
        [number_q_real,ratio_q_real] = biterr(bitTx,bitRx_q_real);
        BitErrorRate_q_real(jj) = ratio_q_real*100; %percentage of error bits
        [number_SISO,ratio_SISO] = biterr(bitTx,bitRx_SISO);
        BitErrorRate_SISO(jj) = ratio_SISO*100; %percentage of error bits
    end

    BER(kk) = mean(BitErrorRate);
    BER_q(kk) = mean(BitErrorRate_q);
    BER_q_real(kk) = mean(BitErrorRate_q_real);
    BER_SISO(kk) = mean(BitErrorRate_SISO);
end

%%
for xx = 1:nSim
    for kk =1:length(tx_power_dBm_real)
        clear BitErrorRate_q_Cvariation 
        for jj = 1:numSimulation
            clear waveform_q_Cvariation gridRx_q_Cvariation bitRx_q_Cvariation ratio_q_Cvariation
            waveform_q_Cvariation = awgn(Waveform(xx).NoNoise(:,kk),Performance(xx).SNR(kk),"measured");

            % Demodulation OFDM of RxSignal
            gridRx_q_Cvariation = nrOFDMDemodulate(waveform_q_Cvariation,nrb,scs,initialNSlot);
            
            % Demodulation QAM of RxSignal
            bitRx_q_Cvariation = qamdemod(gridRx_q_Cvariation,M,'OutputType','bit');
            
            [number_q_Cvariation,ratio_q_Cvariation] = biterr(bitTx,bitRx_q_Cvariation);
            BitErrorRate_q_Cvariation(jj) = ratio_q_Cvariation*100; %percentage of error bits
        end
        BER_q_Cvariation(xx,kk) = mean(BitErrorRate_q_Cvariation);
    end
end
%%
save('BER64.mat','BER_q_Cvariation');
% [min_val, idx_min] = min(BER_q_Cvariation(:,end));
% [max_val, idx_max] = max(BER_q_Cvariation(:,end));
%%
figure(); 
plot(tx_power_dBm_real, [BER_SISO; BER; BER_q; BER_q_real],'LineWidth',3);
legend('wRIS','cRIS','1-qRIS','s1-qRIS','Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');

figure();
plot(tx_power_dBm_real, BER_q_Cvariation(idx_min,:),'LineWidth',1,'LineStyle','--');
hold on;
plot(tx_power_dBm_real, mean(BER_q_Cvariation,1),'LineWidth',1);
plot(tx_power_dBm_real, BER_q_real,'LineWidth',3);
plot(tx_power_dBm_real, BER_q_Cvariation(idx_max,:),'LineWidth',1,'LineStyle','-.');
hold off;
legend('min','mean','nominal','max','Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 24;
set(gca, 'TickLabelInterpreter', 'latex');

%% Functions
function [xx_TxRx, yy_TxRx, zz_TxRx] = SegmentTxRx(TX_loc,RX_loc)
ll_TxRx = RX_loc(1) - TX_loc(1);
mm_TxRx = RX_loc(2) - TX_loc(2);
nn_TxRx = RX_loc(3) - TX_loc(3);
if (ll_TxRx ~= 0) && (mm_TxRx ~= 0) && (nn_TxRx ~= 0)
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
    yy_TxRx = mm_TxRx.*(xx_TxRx-TX_loc(1))/ll_TxRx +TX_loc(2);
    zz_TxRx = nn_TxRx.*(yy_TxRx-TX_loc(2))/mm_TxRx +TX_loc(3);
elseif (ll_TxRx == 0) && (mm_TxRx ~= 0) && (nn_TxRx ~= 0)
    xx_TxRx = TX_loc(1).*ones(1,100);
    if TX_loc(2)<RX_loc(2)
        yy_TxRx = linspace(TX_loc(2),RX_loc(2));
    else
        yy_TxRx = linspace(RX_loc(2),TX_loc(2));
    end
    zz_TxRx = nn_TxRx.*(yy_TxRx-TX_loc(2))/mm_TxRx +TX_loc(3);
elseif (ll_TxRx ~= 0) && (mm_TxRx == 0) && (nn_TxRx ~= 0)
    yy_TxRx = TX_loc(2).*ones(1,100);
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
    zz_TxRx = nn_TxRx.*(xx_TxRx-TX_loc(1))/ll_TxRx +TX_loc(3);
elseif (ll_TxRx ~= 0) && (mm_TxRx ~= 0) && (nn_TxRx == 0)
    zz_TxRx = TX_loc(3).*ones(1,100);
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
    yy_TxRx = mm_TxRx.*(xx_TxRx-TX_loc(1))/ll_TxRx +TX_loc(2);
elseif (ll_TxRx == 0) && (mm_TxRx == 0) && (nn_TxRx ~= 0)
    xx_TxRx = TX_loc(1).*ones(1,100);
    yy_TxRx = TX_loc(2).*ones(1,100);
    if TX_loc(3)<RX_loc(3)
        zz_TxRx = linspace(TX_loc(3),RX_loc(3));
    else
        zz_TxRx = linspace(RX_loc(3),TX_loc(3));
    end
elseif (ll_TxRx == 0) && (mm_TxRx ~= 0) && (nn_TxRx == 0)
    xx_TxRx = TX_loc(1).*ones(1,100);
    zz_TxRx = TX_loc(3).*ones(1,100);
    if TX_loc(2)<RX_loc(2)
        yy_TxRx = linspace(TX_loc(2),RX_loc(2));
    else
        yy_TxRx = linspace(RX_loc(2),TX_loc(2));
    end
elseif (ll_TxRx ~= 0) && (mm_TxRx == 0) && (nn_TxRx == 0)
    yy_TxRx = TX_loc(2).*ones(1,100);
    zz_TxRx = TX_loc(3).*ones(1,100);
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
end
end
%% CREARE UNA TABELLA CON I VALORI DEL BER/SNR/ABR IN CORRISPONDENZA DELLE VARIE CONDIZIONI
% SNR_1bit_ideal = num2str(SNR_q_real(Visualization_point));
% ABR_1bit_ideal = num2str(R_q_real(Visualization_point));
% BER_1bit_real = num2str(BitErrorRate_q_real);
% for ii=1:size(SparamsC0V,2)-1
%     SNR_1bit_Cvariation{ii,1} = num2str(SNR_q_real_Cvariation(Visualization_point,ii));
%     SNR_1bit_Lvariation{ii,1} = num2str(SNR_q_real_Lvariation(Visualization_point,ii));
% 
%     ABR_1bit_Cvariation{ii,1} = num2str(R_q_real_Cvariation(Visualization_point,ii));
%     ABR_1bit_Lvariation{ii,1} = num2str(R_q_real_Lvariation(Visualization_point,ii));
% 
%     BER_1bit_Cvariation{ii,1} = num2str(BitErrorRate_q_real_Cvariation(ii));
%     BER_1bit_Lvariation{ii,1} = num2str(BitErrorRate_q_real_Lvariation(ii));
% end
% for ii = 1:size(SparamsR0V,2)
%     SNR_1bit_Rvariation{ii,1} = num2str(SNR_q_real_Rvariation(Visualization_point,ii));
%     ABR_1bit_Rvariation{ii,1} = num2str(R_q_real_Rvariation(Visualization_point,ii));
%     BER_1bit_Rvariation{ii,1} = num2str(BitErrorRate_q_real_Rvariation(ii));
% end
% Capacitance = {'CAPACITANCE  -> 0.11 pF';'             -> 0.13 pF';'             -> 0.15 pF';'             -> 0.17 pF';'             -> 0.19 pF';'             -> 0.23 pF';'             -> 0.25 pF';'             -> 0.27 pF';'             -> 0.29 pF';'             -> 0.31 pF'};
% Inductance = {'INDUCTANCE   -> 0.6  nH ';'             -> 0.62 nH';'             -> 0.64 nH';'             -> 0.66 nH';'             -> 0.68 nH';'             -> 0.72 nH';'             -> 0.74 nH';'             -> 0.76 nH';'             -> 0.78 nH';'             -> 0.8  nH'};
% 
% SNR_array = [space; SNR_SISO(Visualization_point);space;SNR(Visualization_point);SNR_qq(Visualization_point);SNR_q(Visualization_point); space;SNR_1bit_ideal; space; SNR_1bit_Cvariation; space; SNR_1bit_Lvariation; space; SNR_1bit_Rvariation; space; num2str(SNR_CminCmin); num2str(SNR_CminCmax); num2str(SNR_CmaxCmin); num2str(SNR_CmaxCmax)];
% ABR_array = [space; R_SISO(Visualization_point);space;R(Visualization_point);R_qq(Visualization_point); R_q(Visualization_point); space; ABR_1bit_ideal; space; ABR_1bit_Cvariation; space; ABR_1bit_Lvariation; space; ABR_1bit_Rvariation; space; num2str(R_CminCmin); num2str(R_CminCmax); num2str(R_CmaxCmin); num2str(R_CmaxCmax)];
% BER_array = [space; BitErrorRate_SISO;space;BitErrorRate; BitErrorRate_qq; BitErrorRate_q; space; BER_1bit_real; space; BER_1bit_Cvariation; space; BER_1bit_Lvariation; space; BER_1bit_Rvariation; space; num2str(BitErrorRate_CminCmin); num2str(BitErrorRate_CminCmax); num2str(BitErrorRate_CmaxCmin); num2str(BitErrorRate_CmaxCmax)];
% Condition1 = [sprintf('Frequency = %.2f[GHz]',Frequency/1e9); {'Without RIS'};{'0.21pF/0.45nH/0.6 Ohm'};{'Continuous phase value'};{'Ideal 2 bit'};{'Ideal 1 bit '};' ';{'Real 1 bit '};' ';Capacitance;' '; Inductance; ' ';Resistance; ' '; {'CminCmin'}; {'CminCmax'}; {'CmaxCmin'}; {'CmaxCmax'}];
% 
% Table2 = table(Condition1);
% Table2.('Signal Noise Ratio [dB]') = SNR_array;
% Table2.('Achievable Bit Rate [bits/sec/Hz]') = ABR_array;
% Table2.('Bit Error Rate [%]') = BER_array;
% disp(Table2);

%% 0 dBm

% % risultati n.1
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERSISO1.mat'); BitErrorRate_SISO_1_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERContinuous1.mat'); BitErrorRate_1_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERQuantized1.mat'); BitErrorRate_q_1_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERQuantizedReal1.mat'); BER_1bit_real_1_0dBm = BER_1bit_real; BER_1bit_real_1_0dBm = str2num(BER_1bit_real_1_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BER2bitQuantized1.mat'); BitErrorRate_qq_1_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERCapacitance1.mat'); BitErrorRate_q_real_Cvariation_1_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERInductance1.mat'); BitErrorRate_q_real_Lvariation_1_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERResistance1.mat'); BitErrorRate_q_real_Rvariation_1_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.2
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERSISO2.mat'); BitErrorRate_SISO_2_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERContinuous2.mat'); BitErrorRate_2_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERQuantized2.mat'); BitErrorRate_q_2_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERQuantizedReal2.mat'); BER_1bit_real_2_0dBm = BER_1bit_real; BER_1bit_real_2_0dBm = str2num(BER_1bit_real_2_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BER2bitQuantized2.mat'); BitErrorRate_qq_2_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERCapacitance2.mat'); BitErrorRate_q_real_Cvariation_2_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERInductance2.mat'); BitErrorRate_q_real_Lvariation_2_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERResistance2.mat'); BitErrorRate_q_real_Rvariation_2_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.3
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERSISO3.mat'); BitErrorRate_SISO_3_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERContinuous3.mat'); BitErrorRate_3_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERQuantized3.mat'); BitErrorRate_q_3_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERQuantizedReal3.mat'); BER_1bit_real_3_0dBm = BER_1bit_real; BER_1bit_real_3_0dBm = str2num(BER_1bit_real_3_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BER2bitQuantized3.mat'); BitErrorRate_qq_3_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERCapacitance3.mat'); BitErrorRate_q_real_Cvariation_3_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERInductance3.mat'); BitErrorRate_q_real_Lvariation_3_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERResistance3.mat'); BitErrorRate_q_real_Rvariation_3_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.4
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERSISO4.mat'); BitErrorRate_SISO_4_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERContinuous4.mat'); BitErrorRate_4_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERQuantized4.mat'); BitErrorRate_q_4_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERQuantizedReal4.mat'); BER_1bit_real_4_0dBm = BER_1bit_real; BER_1bit_real_4_0dBm = str2num(BER_1bit_real_4_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BER2bitQuantized4.mat'); BitErrorRate_qq_4_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERCapacitance4.mat'); BitErrorRate_q_real_Cvariation_4_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERInductance4.mat'); BitErrorRate_q_real_Lvariation_4_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERResistance4.mat'); BitErrorRate_q_real_Rvariation_4_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.5
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERSISO5.mat'); BitErrorRate_SISO_5_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERContinuous5.mat'); BitErrorRate_5_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERQuantized5.mat'); BitErrorRate_q_5_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERQuantizedReal5.mat'); BER_1bit_real_5_0dBm = BER_1bit_real; BER_1bit_real_5_0dBm = str2num(BER_1bit_real_5_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BER2bitQuantized5.mat'); BitErrorRate_qq_5_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERCapacitance5.mat'); BitErrorRate_q_real_Cvariation_5_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERInductance5.mat'); BitErrorRate_q_real_Lvariation_5_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERResistance5.mat'); BitErrorRate_q_real_Rvariation_5_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.6
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERSISO6.mat'); BitErrorRate_SISO_6_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERContinuous6.mat'); BitErrorRate_6_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERQuantized6.mat'); BitErrorRate_q_6_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERQuantizedReal6.mat'); BER_1bit_real_6_0dBm = BER_1bit_real; BER_1bit_real_6_0dBm = str2num(BER_1bit_real_6_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BER2bitQuantized6.mat'); BitErrorRate_qq_6_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERCapacitance6.mat'); BitErrorRate_q_real_Cvariation_6_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERInductance6.mat'); BitErrorRate_q_real_Lvariation_6_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERResistance6.mat'); BitErrorRate_q_real_Rvariation_6_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.7
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERSISO7.mat'); BitErrorRate_SISO_7_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERContinuous7.mat'); BitErrorRate_7_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERQuantized7.mat'); BitErrorRate_q_7_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERQuantizedReal7.mat'); BER_1bit_real_7_0dBm = BER_1bit_real; BER_1bit_real_7_0dBm = str2num(BER_1bit_real_7_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BER2bitQuantized7.mat'); BitErrorRate_qq_7_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERCapacitance7.mat'); BitErrorRate_q_real_Cvariation_7_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERInductance7.mat'); BitErrorRate_q_real_Lvariation_7_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERResistance7.mat'); BitErrorRate_q_real_Rvariation_7_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.8
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERSISO8.mat'); BitErrorRate_SISO_8_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERContinuous8.mat'); BitErrorRate_8_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERQuantized8.mat'); BitErrorRate_q_8_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERQuantizedReal8.mat'); BER_1bit_real_8_0dBm = BER_1bit_real; BER_1bit_real_8_0dBm = str2num(BER_1bit_real_8_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BER2bitQuantized8.mat'); BitErrorRate_qq_8_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERCapacitance8.mat'); BitErrorRate_q_real_Cvariation_8_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERInductance8.mat'); BitErrorRate_q_real_Lvariation_8_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERResistance8.mat'); BitErrorRate_q_real_Rvariation_8_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.9
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERSISO9.mat'); BitErrorRate_SISO_9_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERContinuous9.mat'); BitErrorRate_9_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERQuantized9.mat'); BitErrorRate_q_9_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERQuantizedReal9.mat'); BER_1bit_real_9_0dBm = BER_1bit_real; BER_1bit_real_9_0dBm = str2num(BER_1bit_real_9_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BER2bitQuantized9.mat'); BitErrorRate_qq_9_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERCapacitance9.mat'); BitErrorRate_q_real_Cvariation_9_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERInductance9.mat'); BitErrorRate_q_real_Lvariation_9_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERResistance9.mat'); BitErrorRate_q_real_Rvariation_9_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.10
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERSISO10.mat'); BitErrorRate_SISO_10_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERContinuous10.mat'); BitErrorRate_10_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERQuantized10.mat'); BitErrorRate_q_10_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERQuantizedReal10.mat'); BER_1bit_real_10_0dBm = BER_1bit_real; BER_1bit_real_10_0dBm = str2num(BER_1bit_real_10_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BER2bitQuantized10.mat'); BitErrorRate_qq_10_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERCapacitance10.mat'); BitErrorRate_q_real_Cvariation_10_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERInductance10.mat'); BitErrorRate_q_real_Lvariation_10_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERResistance10.mat'); BitErrorRate_q_real_Rvariation_10_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% %% 5 dBm
% 
% % risultati n.1
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERSISO1.mat'); BitErrorRate_SISO_1_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERContinuous1.mat'); BitErrorRate_1_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERQuantized1.mat'); BitErrorRate_q_1_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERQuantizedReal1.mat'); BER_1bit_real_1_5dBm = BER_1bit_real; BER_1bit_real_1_5dBm = str2num(BER_1bit_real_1_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BER2bitQuantized1.mat'); BitErrorRate_qq_1_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERCapacitance1.mat'); BitErrorRate_q_real_Cvariation_1_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERInductance1.mat'); BitErrorRate_q_real_Lvariation_1_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERResistance1.mat'); BitErrorRate_q_real_Rvariation_1_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.2
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERSISO2.mat'); BitErrorRate_SISO_2_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERContinuous2.mat'); BitErrorRate_2_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERQuantized2.mat'); BitErrorRate_q_2_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERQuantizedReal2.mat'); BER_1bit_real_2_5dBm = BER_1bit_real; BER_1bit_real_2_5dBm = str2num(BER_1bit_real_2_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BER2bitQuantized2.mat'); BitErrorRate_qq_2_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERCapacitance2.mat'); BitErrorRate_q_real_Cvariation_2_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERInductance2.mat'); BitErrorRate_q_real_Lvariation_2_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERResistance2.mat'); BitErrorRate_q_real_Rvariation_2_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% % risultati n.3
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERSISO3.mat'); BitErrorRate_SISO_3_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERContinuous3.mat'); BitErrorRate_3_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERQuantized3.mat'); BitErrorRate_q_3_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERQuantizedReal3.mat'); BER_1bit_real_3_5dBm = BER_1bit_real; BER_1bit_real_3_5dBm = str2num(BER_1bit_real_3_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BER2bitQuantized3.mat'); BitErrorRate_qq_3_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERCapacitance3.mat'); BitErrorRate_q_real_Cvariation_3_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERInductance3.mat'); BitErrorRate_q_real_Lvariation_3_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERResistance3.mat'); BitErrorRate_q_real_Rvariation_3_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.4
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERSISO4.mat'); BitErrorRate_SISO_4_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERContinuous4.mat'); BitErrorRate_4_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERQuantized4.mat'); BitErrorRate_q_4_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERQuantizedReal4.mat'); BER_1bit_real_4_5dBm = BER_1bit_real; BER_1bit_real_4_5dBm = str2num(BER_1bit_real_4_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BER2bitQuantized4.mat'); BitErrorRate_qq_4_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERCapacitance4.mat'); BitErrorRate_q_real_Cvariation_4_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERInductance4.mat'); BitErrorRate_q_real_Lvariation_4_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERResistance4.mat'); BitErrorRate_q_real_Rvariation_4_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.5
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERSISO5.mat'); BitErrorRate_SISO_5_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERContinuous5.mat'); BitErrorRate_5_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERQuantized5.mat'); BitErrorRate_q_5_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERQuantizedReal5.mat'); BER_1bit_real_5_5dBm = BER_1bit_real; BER_1bit_real_5_5dBm = str2num(BER_1bit_real_5_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BER2bitQuantized5.mat'); BitErrorRate_qq_5_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERCapacitance5.mat'); BitErrorRate_q_real_Cvariation_5_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERInductance5.mat'); BitErrorRate_q_real_Lvariation_5_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERResistance5.mat'); BitErrorRate_q_real_Rvariation_5_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.6
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERSISO6.mat'); BitErrorRate_SISO_6_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERContinuous6.mat'); BitErrorRate_6_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERQuantized6.mat'); BitErrorRate_q_6_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERQuantizedReal6.mat'); BER_1bit_real_6_5dBm = BER_1bit_real; BER_1bit_real_6_5dBm = str2num(BER_1bit_real_6_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BER2bitQuantized6.mat'); BitErrorRate_qq_6_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERCapacitance6.mat'); BitErrorRate_q_real_Cvariation_6_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERInductance6.mat'); BitErrorRate_q_real_Lvariation_6_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERResistance6.mat'); BitErrorRate_q_real_Rvariation_6_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.7
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERSISO7.mat'); BitErrorRate_SISO_7_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERContinuous7.mat'); BitErrorRate_7_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERQuantized7.mat'); BitErrorRate_q_7_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERQuantizedReal7.mat'); BER_1bit_real_7_5dBm = BER_1bit_real; BER_1bit_real_7_5dBm = str2num(BER_1bit_real_7_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BER2bitQuantized7.mat'); BitErrorRate_qq_7_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERCapacitance7.mat'); BitErrorRate_q_real_Cvariation_7_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERInductance7.mat'); BitErrorRate_q_real_Lvariation_7_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERResistance7.mat'); BitErrorRate_q_real_Rvariation_7_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.8
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERSISO8.mat'); BitErrorRate_SISO_8_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERContinuous8.mat'); BitErrorRate_8_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERQuantized8.mat'); BitErrorRate_q_8_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERQuantizedReal8.mat'); BER_1bit_real_8_5dBm = BER_1bit_real; BER_1bit_real_8_5dBm = str2num(BER_1bit_real_8_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BER2bitQuantized8.mat'); BitErrorRate_qq_8_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERCapacitance8.mat'); BitErrorRate_q_real_Cvariation_8_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERInductance8.mat'); BitErrorRate_q_real_Lvariation_8_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERResistance8.mat'); BitErrorRate_q_real_Rvariation_8_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.9
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERSISO9.mat'); BitErrorRate_SISO_9_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERContinuous9.mat'); BitErrorRate_9_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERQuantized9.mat'); BitErrorRate_q_9_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERQuantizedReal9.mat'); BER_1bit_real_9_5dBm = BER_1bit_real; BER_1bit_real_9_5dBm = str2num(BER_1bit_real_9_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BER2bitQuantized9.mat'); BitErrorRate_qq_9_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERCapacitance9.mat'); BitErrorRate_q_real_Cvariation_9_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERInductance9.mat'); BitErrorRate_q_real_Lvariation_9_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERResistance9.mat'); BitErrorRate_q_real_Rvariation_9_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.10
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERSISO10.mat'); BitErrorRate_SISO_10_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERContinuous10.mat'); BitErrorRate_10_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERQuantized10.mat'); BitErrorRate_q_10_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERQuantizedReal10.mat'); BER_1bit_real_10_5dBm = BER_1bit_real; BER_1bit_real_10_5dBm = str2num(BER_1bit_real_10_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BER2bitQuantized10.mat'); BitErrorRate_qq_10_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERCapacitance10.mat'); BitErrorRate_q_real_Cvariation_10_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERInductance10.mat'); BitErrorRate_q_real_Lvariation_10_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERResistance10.mat'); BitErrorRate_q_real_Rvariation_10_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% %% 10 dBm
% 
% % risultati n.1
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERSISO1.mat'); BitErrorRate_SISO_1_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERContinuous1.mat'); BitErrorRate_1_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERQuantized1.mat'); BitErrorRate_q_1_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERQuantizedReal1.mat'); BER_1bit_real_1_10dBm = BER_1bit_real; BER_1bit_real_1_10dBm = str2num(BER_1bit_real_1_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BER2bitQuantized1.mat'); BitErrorRate_qq_1_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERCapacitance1.mat'); BitErrorRate_q_real_Cvariation_1_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERInductance1.mat'); BitErrorRate_q_real_Lvariation_1_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERResistance1.mat'); BitErrorRate_q_real_Rvariation_1_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.2
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERSISO2.mat'); BitErrorRate_SISO_2_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERContinuous2.mat'); BitErrorRate_2_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERQuantized2.mat'); BitErrorRate_q_2_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERQuantizedReal2.mat'); BER_1bit_real_2_10dBm = BER_1bit_real; BER_1bit_real_2_10dBm = str2num(BER_1bit_real_2_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BER2bitQuantized2.mat'); BitErrorRate_qq_2_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERCapacitance2.mat'); BitErrorRate_q_real_Cvariation_2_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERInductance2.mat'); BitErrorRate_q_real_Lvariation_2_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERResistance2.mat'); BitErrorRate_q_real_Rvariation_2_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.3
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERSISO3.mat'); BitErrorRate_SISO_3_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERContinuous3.mat'); BitErrorRate_3_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERQuantized3.mat'); BitErrorRate_q_3_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERQuantizedReal3.mat'); BER_1bit_real_3_10dBm = BER_1bit_real; BER_1bit_real_3_10dBm = str2num(BER_1bit_real_3_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BER2bitQuantized3.mat'); BitErrorRate_qq_3_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERCapacitance3.mat'); BitErrorRate_q_real_Cvariation_3_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERInductance3.mat'); BitErrorRate_q_real_Lvariation_3_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERResistance3.mat'); BitErrorRate_q_real_Rvariation_3_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.4
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERSISO4.mat'); BitErrorRate_SISO_4_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERContinuous4.mat'); BitErrorRate_4_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERQuantized4.mat'); BitErrorRate_q_4_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERQuantizedReal4.mat'); BER_1bit_real_4_10dBm = BER_1bit_real; BER_1bit_real_4_10dBm = str2num(BER_1bit_real_4_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BER2bitQuantized4.mat'); BitErrorRate_qq_4_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERCapacitance4.mat'); BitErrorRate_q_real_Cvariation_4_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERInductance4.mat'); BitErrorRate_q_real_Lvariation_4_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERResistance4.mat'); BitErrorRate_q_real_Rvariation_4_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.5
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERSISO5.mat'); BitErrorRate_SISO_5_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERContinuous5.mat'); BitErrorRate_5_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERQuantized5.mat'); BitErrorRate_q_5_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERQuantizedReal5.mat'); BER_1bit_real_5_10dBm = BER_1bit_real; BER_1bit_real_5_10dBm = str2num(BER_1bit_real_5_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BER2bitQuantized5.mat'); BitErrorRate_qq_5_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERCapacitance5.mat'); BitErrorRate_q_real_Cvariation_5_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERInductance5.mat'); BitErrorRate_q_real_Lvariation_5_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERResistance5.mat'); BitErrorRate_q_real_Rvariation_5_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.6
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERSISO6.mat'); BitErrorRate_SISO_6_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERContinuous6.mat'); BitErrorRate_6_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERQuantized6.mat'); BitErrorRate_q_6_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERQuantizedReal6.mat'); BER_1bit_real_6_10dBm = BER_1bit_real; BER_1bit_real_6_10dBm = str2num(BER_1bit_real_6_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BER2bitQuantized6.mat'); BitErrorRate_qq_6_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERCapacitance6.mat'); BitErrorRate_q_real_Cvariation_6_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERInductance6.mat'); BitErrorRate_q_real_Lvariation_6_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERResistance6.mat'); BitErrorRate_q_real_Rvariation_6_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.7
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERSISO7.mat'); BitErrorRate_SISO_7_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERContinuous7.mat'); BitErrorRate_7_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERQuantized7.mat'); BitErrorRate_q_7_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERQuantizedReal7.mat'); BER_1bit_real_7_10dBm = BER_1bit_real; BER_1bit_real_7_10dBm = str2num(BER_1bit_real_7_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BER2bitQuantized7.mat'); BitErrorRate_qq_7_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERCapacitance7.mat'); BitErrorRate_q_real_Cvariation_7_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERInductance7.mat'); BitErrorRate_q_real_Lvariation_7_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERResistance7.mat'); BitErrorRate_q_real_Rvariation_7_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.8
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERSISO8.mat'); BitErrorRate_SISO_8_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERContinuous8.mat'); BitErrorRate_8_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERQuantized8.mat'); BitErrorRate_q_8_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERQuantizedReal8.mat'); BER_1bit_real_8_10dBm = BER_1bit_real; BER_1bit_real_8_10dBm = str2num(BER_1bit_real_8_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BER2bitQuantized8.mat'); BitErrorRate_qq_8_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERCapacitance8.mat'); BitErrorRate_q_real_Cvariation_8_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERInductance8.mat'); BitErrorRate_q_real_Lvariation_8_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERResistance8.mat'); BitErrorRate_q_real_Rvariation_8_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.9
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERSISO9.mat'); BitErrorRate_SISO_9_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERContinuous9.mat'); BitErrorRate_9_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERQuantized9.mat'); BitErrorRate_q_9_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERQuantizedReal9.mat'); BER_1bit_real_9_10dBm = BER_1bit_real; BER_1bit_real_9_10dBm = str2num(BER_1bit_real_9_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BER2bitQuantized9.mat'); BitErrorRate_qq_9_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERCapacitance9.mat'); BitErrorRate_q_real_Cvariation_9_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERInductance9.mat'); BitErrorRate_q_real_Lvariation_9_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERResistance9.mat'); BitErrorRate_q_real_Rvariation_9_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.10
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERSISO10.mat'); BitErrorRate_SISO_10_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERContinuous10.mat'); BitErrorRate_10_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERQuantized10.mat'); BitErrorRate_q_10_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERQuantizedReal10.mat'); BER_1bit_real_10_10dBm = BER_1bit_real; BER_1bit_real_10_10dBm = str2num(BER_1bit_real_10_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BER2bitQuantized10.mat'); BitErrorRate_qq_10_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERCapacitance10.mat'); BitErrorRate_q_real_Cvariation_10_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERInductance10.mat'); BitErrorRate_q_real_Lvariation_10_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERResistance10.mat'); BitErrorRate_q_real_Rvariation_10_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% %% 0 dBm
% BitErrorRate_SISO_results_0dBm = [BitErrorRate_SISO_1_0dBm; BitErrorRate_SISO_2_0dBm; BitErrorRate_SISO_3_0dBm; BitErrorRate_SISO_4_0dBm; BitErrorRate_SISO_5_0dBm; BitErrorRate_SISO_6_0dBm; BitErrorRate_SISO_7_0dBm; BitErrorRate_SISO_8_0dBm; BitErrorRate_SISO_9_0dBm; BitErrorRate_SISO_10_0dBm];
% 
% BitErrorRate_results_0dBm = [BitErrorRate_1_0dBm; BitErrorRate_2_0dBm; BitErrorRate_3_0dBm; BitErrorRate_4_0dBm; BitErrorRate_5_0dBm; BitErrorRate_6_0dBm; BitErrorRate_7_0dBm; BitErrorRate_8_0dBm; BitErrorRate_9_0dBm; BitErrorRate_10_0dBm];
% 
% BitErrorRate_q_results_0dBm = [BitErrorRate_q_1_0dBm; BitErrorRate_q_2_0dBm; BitErrorRate_q_3_0dBm; BitErrorRate_q_4_0dBm; BitErrorRate_q_5_0dBm; BitErrorRate_q_6_0dBm; BitErrorRate_q_7_0dBm; BitErrorRate_q_8_0dBm; BitErrorRate_q_9_0dBm; BitErrorRate_q_10_0dBm];
% 
% BER_1bit_real_results_0dBm = [BER_1bit_real_1_0dBm; BER_1bit_real_2_0dBm; BER_1bit_real_3_0dBm; BER_1bit_real_4_0dBm; BER_1bit_real_5_0dBm; BER_1bit_real_6_0dBm; BER_1bit_real_7_0dBm; BER_1bit_real_8_0dBm; BER_1bit_real_9_0dBm; BER_1bit_real_10_0dBm];
% 
% BitErrorRate_qq_results_0dBm = [BitErrorRate_qq_1_0dBm; BitErrorRate_qq_2_0dBm; BitErrorRate_qq_3_0dBm; BitErrorRate_qq_4_0dBm; BitErrorRate_qq_5_0dBm; BitErrorRate_qq_6_0dBm; BitErrorRate_qq_7_0dBm; BitErrorRate_qq_8_0dBm; BitErrorRate_qq_9_0dBm; BitErrorRate_qq_10_0dBm];
% 
% BitErrorRate_q_real_Cvariation_results_0dBm = [BitErrorRate_q_real_Cvariation_1_0dBm; BitErrorRate_q_real_Cvariation_2_0dBm; BitErrorRate_q_real_Cvariation_3_0dBm; BitErrorRate_q_real_Cvariation_4_0dBm; BitErrorRate_q_real_Cvariation_5_0dBm; BitErrorRate_q_real_Cvariation_6_0dBm; BitErrorRate_q_real_Cvariation_7_0dBm; BitErrorRate_q_real_Cvariation_8_0dBm; BitErrorRate_q_real_Cvariation_9_0dBm; BitErrorRate_q_real_Cvariation_10_0dBm];
% 
% BitErrorRate_q_real_Lvariation_results_0dBm = [BitErrorRate_q_real_Lvariation_1_0dBm; BitErrorRate_q_real_Lvariation_2_0dBm; BitErrorRate_q_real_Lvariation_3_0dBm; BitErrorRate_q_real_Lvariation_4_0dBm; BitErrorRate_q_real_Lvariation_5_0dBm; BitErrorRate_q_real_Lvariation_6_0dBm; BitErrorRate_q_real_Lvariation_7_0dBm; BitErrorRate_q_real_Lvariation_8_0dBm; BitErrorRate_q_real_Lvariation_9_0dBm; BitErrorRate_q_real_Lvariation_10_0dBm];
% 
% BitErrorRate_q_real_Rvariation_results_0dBm = [BitErrorRate_q_real_Rvariation_1_0dBm; BitErrorRate_q_real_Rvariation_2_0dBm; BitErrorRate_q_real_Rvariation_3_0dBm; BitErrorRate_q_real_Rvariation_4_0dBm; BitErrorRate_q_real_Rvariation_5_0dBm; BitErrorRate_q_real_Rvariation_6_0dBm; BitErrorRate_q_real_Rvariation_7_0dBm; BitErrorRate_q_real_Rvariation_8_0dBm; BitErrorRate_q_real_Rvariation_9_0dBm; BitErrorRate_q_real_Rvariation_10_0dBm];
% 
% BitErrorRate_SISO_mean_0dBm = mean(BitErrorRate_SISO_results_0dBm);
% BitErrorRate_mean_0dBm = mean(BitErrorRate_results_0dBm);
% BitErrorRate_q_mean_0dBm = mean(BitErrorRate_q_results_0dBm);
% BER_1bit_real_mean_0dBm = mean(BER_1bit_real_results_0dBm);
% BitErrorRate_qq_mean_0dBm = mean(BitErrorRate_qq_results_0dBm);
% BitErrorRate_q_real_Cvariation_mean_0dBm = mean(BitErrorRate_q_real_Cvariation_results_0dBm);
% BitErrorRate_q_real_Lvariation_mean_0dBm = mean(BitErrorRate_q_real_Lvariation_results_0dBm);
% BitErrorRate_q_real_Rvariation_mean_0dBm = mean(BitErrorRate_q_real_Rvariation_results_0dBm);
% 
% BitErrorRate_SISO_var_0dBm = var(BitErrorRate_SISO_results_0dBm);
% BitErrorRate_var_0dBm = var(BitErrorRate_results_0dBm);
% BitErrorRate_q_var_0dBm = var(BitErrorRate_q_results_0dBm);
% BER_1bit_real_var_0dBm = var(BER_1bit_real_results_0dBm);
% BitErrorRate_qq_var_0dBm = var(BitErrorRate_qq_results_0dBm);
% BitErrorRate_q_real_Cvariation_var_0dBm = var(BitErrorRate_q_real_Cvariation_results_0dBm);
% BitErrorRate_q_real_Lvariation_var_0dBm = var(BitErrorRate_q_real_Lvariation_results_0dBm);
% BitErrorRate_q_real_Rvariation_var_0dBm = var(BitErrorRate_q_real_Rvariation_results_0dBm);
% 
% %% 5 dBm
% BitErrorRate_SISO_results_5dBm = [BitErrorRate_SISO_1_5dBm; BitErrorRate_SISO_2_5dBm; BitErrorRate_SISO_3_5dBm; BitErrorRate_SISO_4_5dBm; BitErrorRate_SISO_5_5dBm; BitErrorRate_SISO_6_5dBm; BitErrorRate_SISO_7_5dBm; BitErrorRate_SISO_8_5dBm; BitErrorRate_SISO_9_5dBm; BitErrorRate_SISO_10_5dBm];
% 
% BitErrorRate_results_5dBm = [BitErrorRate_1_5dBm; BitErrorRate_2_5dBm; BitErrorRate_3_5dBm; BitErrorRate_4_5dBm; BitErrorRate_5_5dBm; BitErrorRate_6_5dBm; BitErrorRate_7_5dBm; BitErrorRate_8_5dBm; BitErrorRate_9_5dBm; BitErrorRate_10_5dBm];
% 
% BitErrorRate_q_results_5dBm = [BitErrorRate_q_1_5dBm; BitErrorRate_q_2_5dBm; BitErrorRate_q_3_5dBm; BitErrorRate_q_4_5dBm; BitErrorRate_q_5_5dBm; BitErrorRate_q_6_5dBm; BitErrorRate_q_7_5dBm; BitErrorRate_q_8_5dBm; BitErrorRate_q_9_5dBm; BitErrorRate_q_10_5dBm];
% 
% BER_1bit_real_results_5dBm = [BER_1bit_real_1_5dBm; BER_1bit_real_2_5dBm; BER_1bit_real_3_5dBm; BER_1bit_real_4_5dBm; BER_1bit_real_5_5dBm; BER_1bit_real_6_5dBm; BER_1bit_real_7_5dBm; BER_1bit_real_8_5dBm; BER_1bit_real_9_5dBm; BER_1bit_real_10_5dBm];
% 
% BitErrorRate_qq_results_5dBm = [BitErrorRate_qq_1_5dBm; BitErrorRate_qq_2_5dBm; BitErrorRate_qq_3_5dBm; BitErrorRate_qq_4_5dBm; BitErrorRate_qq_5_5dBm; BitErrorRate_qq_6_5dBm; BitErrorRate_qq_7_5dBm; BitErrorRate_qq_8_5dBm; BitErrorRate_qq_9_5dBm; BitErrorRate_qq_10_5dBm];
% 
% BitErrorRate_q_real_Cvariation_results_5dBm = [BitErrorRate_q_real_Cvariation_1_5dBm; BitErrorRate_q_real_Cvariation_2_5dBm; BitErrorRate_q_real_Cvariation_3_5dBm; BitErrorRate_q_real_Cvariation_4_5dBm; BitErrorRate_q_real_Cvariation_5_5dBm; BitErrorRate_q_real_Cvariation_6_5dBm; BitErrorRate_q_real_Cvariation_7_5dBm; BitErrorRate_q_real_Cvariation_8_5dBm; BitErrorRate_q_real_Cvariation_9_5dBm; BitErrorRate_q_real_Cvariation_10_5dBm];
% 
% BitErrorRate_q_real_Lvariation_results_5dBm = [BitErrorRate_q_real_Lvariation_1_5dBm; BitErrorRate_q_real_Lvariation_2_5dBm; BitErrorRate_q_real_Lvariation_3_5dBm; BitErrorRate_q_real_Lvariation_4_5dBm; BitErrorRate_q_real_Lvariation_5_5dBm; BitErrorRate_q_real_Lvariation_6_5dBm; BitErrorRate_q_real_Lvariation_7_5dBm; BitErrorRate_q_real_Lvariation_8_5dBm; BitErrorRate_q_real_Lvariation_9_5dBm; BitErrorRate_q_real_Lvariation_10_5dBm];
% 
% BitErrorRate_q_real_Rvariation_results_5dBm = [BitErrorRate_q_real_Rvariation_1_5dBm; BitErrorRate_q_real_Rvariation_2_5dBm; BitErrorRate_q_real_Rvariation_3_5dBm; BitErrorRate_q_real_Rvariation_4_5dBm; BitErrorRate_q_real_Rvariation_5_5dBm; BitErrorRate_q_real_Rvariation_6_5dBm; BitErrorRate_q_real_Rvariation_7_5dBm; BitErrorRate_q_real_Rvariation_8_5dBm; BitErrorRate_q_real_Rvariation_9_5dBm; BitErrorRate_q_real_Rvariation_10_5dBm];
% 
% BitErrorRate_SISO_mean_5dBm = mean(BitErrorRate_SISO_results_5dBm);
% BitErrorRate_mean_5dBm = mean(BitErrorRate_results_5dBm);
% BitErrorRate_q_mean_5dBm = mean(BitErrorRate_q_results_5dBm);
% BER_1bit_real_mean_5dBm = mean(BER_1bit_real_results_5dBm);
% BitErrorRate_qq_mean_5dBm = mean(BitErrorRate_qq_results_5dBm);
% BitErrorRate_q_real_Cvariation_mean_5dBm = mean(BitErrorRate_q_real_Cvariation_results_5dBm);
% BitErrorRate_q_real_Lvariation_mean_5dBm = mean(BitErrorRate_q_real_Lvariation_results_5dBm);
% BitErrorRate_q_real_Rvariation_mean_5dBm = mean(BitErrorRate_q_real_Rvariation_results_5dBm);
% 
% BitErrorRate_SISO_var_5dBm = var(BitErrorRate_SISO_results_5dBm);
% BitErrorRate_var_5dBm = var(BitErrorRate_results_5dBm);
% BitErrorRate_q_var_5dBm = var(BitErrorRate_q_results_5dBm);
% BER_1bit_real_var_5dBm = var(BER_1bit_real_results_5dBm);
% BitErrorRate_qq_var_5dBm = var(BitErrorRate_qq_results_5dBm);
% BitErrorRate_q_real_Cvariation_var_5dBm = var(BitErrorRate_q_real_Cvariation_results_5dBm);
% BitErrorRate_q_real_Lvariation_var_5dBm = var(BitErrorRate_q_real_Lvariation_results_5dBm);
% BitErrorRate_q_real_Rvariation_var_5dBm = var(BitErrorRate_q_real_Rvariation_results_5dBm);
% 
% %% 10 dBm
% BitErrorRate_SISO_results_10dBm = [BitErrorRate_SISO_1_10dBm; BitErrorRate_SISO_2_10dBm; BitErrorRate_SISO_3_10dBm; BitErrorRate_SISO_4_10dBm; BitErrorRate_SISO_5_10dBm; BitErrorRate_SISO_6_10dBm; BitErrorRate_SISO_7_10dBm; BitErrorRate_SISO_8_10dBm; BitErrorRate_SISO_9_10dBm; BitErrorRate_SISO_10_10dBm];
% 
% BitErrorRate_results_10dBm = [BitErrorRate_1_10dBm; BitErrorRate_2_10dBm; BitErrorRate_3_10dBm; BitErrorRate_4_10dBm; BitErrorRate_5_10dBm; BitErrorRate_6_10dBm; BitErrorRate_7_10dBm; BitErrorRate_8_10dBm; BitErrorRate_9_10dBm; BitErrorRate_10_10dBm];
% 
% BitErrorRate_q_results_10dBm = [BitErrorRate_q_1_10dBm; BitErrorRate_q_2_10dBm; BitErrorRate_q_3_10dBm; BitErrorRate_q_4_10dBm; BitErrorRate_q_5_10dBm; BitErrorRate_q_6_10dBm; BitErrorRate_q_7_10dBm; BitErrorRate_q_8_10dBm; BitErrorRate_q_9_10dBm; BitErrorRate_q_10_10dBm];
% 
% BER_1bit_real_results_10dBm = [BER_1bit_real_1_10dBm; BER_1bit_real_2_10dBm; BER_1bit_real_3_10dBm; BER_1bit_real_4_10dBm; BER_1bit_real_5_10dBm; BER_1bit_real_6_10dBm; BER_1bit_real_7_10dBm; BER_1bit_real_8_10dBm; BER_1bit_real_9_10dBm; BER_1bit_real_10_10dBm];
% 
% BitErrorRate_qq_results_10dBm = [BitErrorRate_qq_1_10dBm; BitErrorRate_qq_2_10dBm; BitErrorRate_qq_3_10dBm; BitErrorRate_qq_4_10dBm; BitErrorRate_qq_5_10dBm; BitErrorRate_qq_6_10dBm; BitErrorRate_qq_7_10dBm; BitErrorRate_qq_8_10dBm; BitErrorRate_qq_9_10dBm; BitErrorRate_qq_10_10dBm];
% 
% BitErrorRate_q_real_Cvariation_results_10dBm = [BitErrorRate_q_real_Cvariation_1_10dBm; BitErrorRate_q_real_Cvariation_2_10dBm; BitErrorRate_q_real_Cvariation_3_10dBm; BitErrorRate_q_real_Cvariation_4_10dBm; BitErrorRate_q_real_Cvariation_5_10dBm; BitErrorRate_q_real_Cvariation_6_10dBm; BitErrorRate_q_real_Cvariation_7_10dBm; BitErrorRate_q_real_Cvariation_8_10dBm; BitErrorRate_q_real_Cvariation_9_10dBm; BitErrorRate_q_real_Cvariation_10_10dBm];
% 
% BitErrorRate_q_real_Lvariation_results_10dBm = [BitErrorRate_q_real_Lvariation_1_10dBm; BitErrorRate_q_real_Lvariation_2_10dBm; BitErrorRate_q_real_Lvariation_3_10dBm; BitErrorRate_q_real_Lvariation_4_10dBm; BitErrorRate_q_real_Lvariation_5_10dBm; BitErrorRate_q_real_Lvariation_6_10dBm; BitErrorRate_q_real_Lvariation_7_10dBm; BitErrorRate_q_real_Lvariation_8_10dBm; BitErrorRate_q_real_Lvariation_9_10dBm; BitErrorRate_q_real_Lvariation_10_10dBm];
% 
% BitErrorRate_q_real_Rvariation_results_10dBm = [BitErrorRate_q_real_Rvariation_1_10dBm; BitErrorRate_q_real_Rvariation_2_10dBm; BitErrorRate_q_real_Rvariation_3_10dBm; BitErrorRate_q_real_Rvariation_4_10dBm; BitErrorRate_q_real_Rvariation_5_10dBm; BitErrorRate_q_real_Rvariation_6_10dBm; BitErrorRate_q_real_Rvariation_7_10dBm; BitErrorRate_q_real_Rvariation_8_10dBm; BitErrorRate_q_real_Rvariation_9_10dBm; BitErrorRate_q_real_Rvariation_10_10dBm];
% 
% BitErrorRate_SISO_mean_10dBm = mean(BitErrorRate_SISO_results_10dBm);
% BitErrorRate_mean_10dBm = mean(BitErrorRate_results_10dBm);
% BitErrorRate_q_mean_10dBm = mean(BitErrorRate_q_results_10dBm);
% BER_1bit_real_mean_10dBm = mean(BER_1bit_real_results_10dBm);
% BitErrorRate_qq_mean_10dBm = mean(BitErrorRate_qq_results_10dBm);
% BitErrorRate_q_real_Cvariation_mean_10dBm = mean(BitErrorRate_q_real_Cvariation_results_10dBm);
% BitErrorRate_q_real_Lvariation_mean_10dBm = mean(BitErrorRate_q_real_Lvariation_results_10dBm);
% BitErrorRate_q_real_Rvariation_mean_10dBm = mean(BitErrorRate_q_real_Rvariation_results_10dBm);
% 
% BitErrorRate_SISO_var_10dBm = var(BitErrorRate_SISO_results_10dBm);
% BitErrorRate_var_10dBm = var(BitErrorRate_results_10dBm);
% BitErrorRate_q_var_10dBm = var(BitErrorRate_q_results_10dBm);
% BER_1bit_real_var_10dBm = var(BER_1bit_real_results_10dBm);
% BitErrorRate_qq_var_10dBm = var(BitErrorRate_qq_results_10dBm);
% BitErrorRate_q_real_Cvariation_var_10dBm = var(BitErrorRate_q_real_Cvariation_results_10dBm);
% BitErrorRate_q_real_Lvariation_var_10dBm = var(BitErrorRate_q_real_Lvariation_results_10dBm);
% BitErrorRate_q_real_Rvariation_var_10dBm = var(BitErrorRate_q_real_Rvariation_results_10dBm);
% %% Creare il grafico a barre
% medie_0dBm = [BitErrorRate_SISO_mean_0dBm,BitErrorRate_mean_0dBm,BitErrorRate_qq_mean_0dBm,BitErrorRate_q_mean_0dBm,BER_1bit_real_mean_0dBm];
% varianze_0dBm = [BitErrorRate_SISO_var_0dBm,BitErrorRate_var_0dBm,BitErrorRate_qq_var_0dBm,BitErrorRate_q_var_0dBm,BER_1bit_real_var_0dBm];
% 
% figure;
% hold on;
% bar(medie_0dBm, 'FaceColor', [0.4 0.6 0.8]); % Cambia il colore delle barre
% errorbar(1:5, medie_0dBm, varianze_0dBm, 'k', 'LineWidth', 2, 'LineStyle', 'none'); % Cambia colore e larghezza delle barre di errore
% hold off;
% 
% % Etichettare gli assi
% xlabel('Simulated scenario [3.5 GHz]');
% ylabel('BER [%]');
% title('Mean and variance at 0 dBm');
% xticks([1 2 3 4 5]);
% xticklabels({'Without RIS', 'Continuous RIS', '2-bits quantized', '1-bit quantized',['real-' ...
%     ' 1-bit quantized']});
% 
% % Aggiungere una leggenda
% legend({'mean', 'variance'});
% ax = gca;
% ax.FontSize = 18;
% 
% % 5 dBm
% medie_5dBm = [BitErrorRate_SISO_mean_5dBm,BitErrorRate_mean_5dBm,BitErrorRate_qq_mean_5dBm,BitErrorRate_q_mean_5dBm,BER_1bit_real_mean_5dBm];
% varianze_5dBm = [BitErrorRate_SISO_var_5dBm,BitErrorRate_var_5dBm,BitErrorRate_qq_var_5dBm,BitErrorRate_q_var_5dBm,BER_1bit_real_var_5dBm];
% 
% figure;
% hold on;
% bar(medie_5dBm, 'FaceColor', [0.4 0.6 0.8]); % Cambia il colore delle barre
% errorbar(1:5, medie_5dBm, varianze_5dBm, 'k', 'LineWidth', 2, 'LineStyle', 'none'); % Cambia colore e larghezza delle barre di errore
% hold off;
% 
% % Etichettare gli assi
% xlabel('Simulated scenario [3.5 GHz]');
% ylabel('BER [%]');
% title('Mean and variance at 5 dBm');
% xticks([1 2 3 4 5]);
% xticklabels({'Without RIS', 'Continuous RIS', '2-bits quantized', '1-bit quantized',['real-' ...
%     ' 1-bit quantized']});
% 
% % Aggiungere una leggenda
% legend({'mean', 'variance'});
% ax = gca;
% ax.FontSize = 18;
% 
% % 10 dBm
% medie_10dBm = [BitErrorRate_SISO_mean_10dBm,BitErrorRate_mean_10dBm,BitErrorRate_qq_mean_10dBm,BitErrorRate_q_mean_10dBm,BER_1bit_real_mean_10dBm];
% varianze_10dBm = [BitErrorRate_SISO_var_10dBm,BitErrorRate_var_10dBm,BitErrorRate_qq_var_10dBm,BitErrorRate_q_var_10dBm,BER_1bit_real_var_10dBm];
% 
% figure;
% hold on;
% bar(medie_10dBm, 'FaceColor', [0.4 0.6 0.8]); % Cambia il colore delle barre
% errorbar(1:5, medie_10dBm, varianze_10dBm, 'k', 'LineWidth', 2, 'LineStyle', 'none'); % Cambia colore e larghezza delle barre di errore
% hold off;
% 
% % Etichettare gli assi
% xlabel('Simulated scenario [3.5 GHz]');
% ylabel('BER [%]');
% title('Mean and variance at 10 dBm');
% xticks([1 2 3 4 5]);
% xticklabels({'Without RIS', 'Continuous RIS', '2-bits quantized', '1-bit quantized',['real-' ...
%     ' 1-bit quantized']});
% 
% % Aggiungere una leggenda
% legend({'mean', 'variance'});
% ax = gca;
% ax.FontSize = 18;
% %%
% % save('BER_SISO_mean.mat', 'BitErrorRate_SISO_mean');
% % save('BER_continuous_mean.mat', 'BitErrorRate_mean');
% % save('BER_quantized_mean.mat', 'BitErrorRate_q_mean');
% % save('BER_Realquantized_mean.mat', 'BER_1bit_real_mean');
% % save('BER_Real2bitsquantized_mean.mat', 'BitErrorRate_qq_mean');
% % save('BER_Cvariation_mean.mat', 'BitErrorRate_q_real_Cvariation_mean');
% % save('BER_Lvariation_mean.mat', 'BitErrorRate_q_real_Lvariation_mean');
% % save('BER_Rvariation_mean.mat', 'BitErrorRate_q_real_Rvariation_mean');
% % 
% % save('BER_SISO_var.mat', 'BitErrorRate_SISO_var');
% % save('BER_continuous_var.mat', 'BitErrorRate_var');
% % save('BER_quantized_var.mat', 'BitErrorRate_q_var');
% % save('BER_Realquantized_var.mat', 'BER_1bit_real_var');
% % save('BER_Real2bitsquantized_var.mat', 'BitErrorRate_qq_var');
% % save('BER_Cvariation_var.mat', 'BitErrorRate_q_real_Cvariation_var');
% % save('BER_Lvariation_var.mat', 'BitErrorRate_q_real_Lvariation_var');
% % save('BER_Rvariation_var.mat', 'BitErrorRate_q_real_Rvariation_var');
% %%
% SimulatedScenario = {'Without RIS','Continuous phase','2-bits quantized','1-bit quantized','real 1-bit quantized'};
% figure, boxplot([BitErrorRate_SISO_results_0dBm,BitErrorRate_results_0dBm,BitErrorRate_qq_results_0dBm,BitErrorRate_q_results_0dBm,BER_1bit_real_results_0dBm],SimulatedScenario);
% ax = gca;
% ax.FontSize = 18; grid on, axis tight;
% xlabel('Simulated scenario [3.5 GHz]'); ylabel('BER [%]');
% title('Distribution of BER at 0 dBm');
% 
% figure, boxplot([BitErrorRate_SISO_results_5dBm,BitErrorRate_results_5dBm,BitErrorRate_qq_results_5dBm,BitErrorRate_q_results_5dBm,BER_1bit_real_results_5dBm],SimulatedScenario);
% ax = gca;
% ax.FontSize = 18; grid on, axis tight;
% xlabel('Simulated scenario [3.5 GHz]'); ylabel('BER [%]');
% title('Distribution of BER at 5 dBm');
% 
% figure, boxplot([BitErrorRate_SISO_results_10dBm,BitErrorRate_results_10dBm,BitErrorRate_qq_results_10dBm,BitErrorRate_q_results_10dBm,BER_1bit_real_results_10dBm],SimulatedScenario);
% ax = gca;
% ax.FontSize = 18; grid on, axis tight;
% xlabel('Simulated scenario [3.5 GHz]'); ylabel('BER [%]');
% title('Distribution of BER at 10 dBm');
% 
% %% display of room
% xMax = 7; yMax = 6; zMax = 4;
% 
% figure;
% RX_loc(1) = -RX_loc(1);
% plot3(TX_loc(1),TX_loc(2),TX_loc(3),'k^','LineWidth',3);grid on;hold on;
% plot3(RX_loc(1),RX_loc(2),RX_loc(3),'k^','LineWidth',3);
% x1_obs = 3; x2_obs = xMax; 
% y1_obs = 3; y2_obs = 3.2;
% z1_obs = 0; z2_obs = zMax;
% % for pp = 1: NN
% %     plot3(xunit(pp),yunit(pp),RIS_loc(3),'x','Color','r');
% %     %text(xunit(pp),yunit(pp),RIS_loc(3), 'Rx','FontSize',14);
% % end
% %plot3(ones(1,N_points)*RX_loc(1),y_near,z_near,'x','Color','r');
% %plot3(xunit,yunit,ones(1,NN)*RIS_loc(3),'LineWidth',3,'Color','b');
% %text(1.3,1,'Circular Path of Rx','Color','blue','FontSize',14);
% plot3(RIS_loc(1),RIS_loc(2),RIS_loc(3),'kpentagram','LineWidth',3)
% xlabel('x direction [m]');ylabel('y direction [m]');zlabel('z direction [m]');
% text(TX_loc(1),TX_loc(2),TX_loc(3),'  Tx','FontSize',24);
% text(RX_loc(1),RX_loc(2),RX_loc(3),'  Rx','FontSize',24);
% text(RIS_loc(1),RIS_loc(2),RIS_loc(3),'  RIS','FontSize',24);
% axis([0 xMax 0 yMax 0 zMax]);
% xx1 = x1_obs*ones(1000); yy1 = y1_obs*ones(1000); zz1 = linspace(z1_obs,z2_obs,1000);
% xx2 = x1_obs*ones(1000); yy2 = y2_obs*ones(1000); zz2 = linspace(z1_obs,z2_obs,1000);
% xx3 = x2_obs*ones(1000); yy3 = y1_obs*ones(1000); zz3 = linspace(z1_obs,z2_obs,1000);
% xx4 = x2_obs*ones(1000); yy4 = y2_obs*ones(1000); zz4 = linspace(z1_obs,z2_obs,1000);
% 
% plot3(xx1,yy1,zz1,'r','LineWidth',3); plot3(xx2,yy2,zz2,'r','LineWidth',3); plot3(xx3,yy3,zz3,'r','LineWidth',3); plot3(xx4,yy4,zz4,'r','LineWidth',3);
% xx11 = linspace(x1_obs,x2_obs,1000); yy11 = y1_obs*ones(1000); zz11 = z1_obs*ones(1000);
% xx22 = linspace(x1_obs,x2_obs,1000); yy22 = y2_obs*ones(1000); zz22 = z1_obs*ones(1000);
% xx33 = linspace(x1_obs,x2_obs,1000); yy33 = y1_obs*ones(1000); zz33 = z2_obs*ones(1000);
% xx44 = linspace(x1_obs,x2_obs,1000); yy44 = y2_obs*ones(1000); zz44 = z2_obs*ones(1000);
% plot3(xx11,yy11,zz11,'r','LineWidth',3); plot3(xx22,yy22,zz22,'r','LineWidth',3); plot3(xx33,yy33,zz33,'r','LineWidth',3); plot3(xx44,yy44,zz44,'r','LineWidth',3);
% xx111 = x1_obs*ones(1000); yy111 = linspace(y1_obs,y2_obs,1000); zz111 = z1_obs*ones(1000);
% xx222 = x1_obs*ones(1000); yy222 = linspace(y1_obs,y2_obs,1000); zz222 = z2_obs*ones(1000);
% xx333 = x2_obs*ones(1000); yy333 = linspace(y1_obs,y2_obs,1000); zz333 = z1_obs*ones(1000);
% xx444 = x2_obs*ones(1000); yy444 = linspace(y1_obs,y2_obs,1000); zz444 = z2_obs*ones(1000);
% plot3(xx111,yy111,zz111,'r','LineWidth',3); plot3(xx222,yy222,zz222,'r','LineWidth',3); plot3(xx333,yy333,zz333,'r','LineWidth',3); plot3(xx444,yy444,zz444,'r','LineWidth',3);
% 
% hold off;
% %title('Simulated environment');
% ax = gca;
% ax.FontSize = 24;

%%

% refconst = qammod(0:M-1,M,UnitAveragePower=true);
% constellationDiagram = comm.ConstellationDiagram( ...
%     NumInputPorts=5, ...
%     XLimits=[-1.4 1.4], ...
%     YLimits=[-1.4 1.4], ...
%     ReferenceConstellation=refconst, ...
%     ChannelNames={"Tx","Rx_RIS","Rx","1-bit quantized","2-bit quantized"});
% 
% constellationDiagram(gridTx(:),gridRx(:),grid_SISO(:),gridRx_q(:),gridRx_qq(:));

%%
% Pn = -100; %dB
% 
% SignalRx_C = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster)^2));
% SignalRx_Cq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Clusterq)^2));
% SignalRx_Cqq= tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Clusterqq)^2));
% 
% SignalRx_wC = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster)^2));
% SignalRx_wCq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wClusterq)^2));
% SignalRx_wCqq =tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wClusterqq)^2));
% 
% SignalRx_imagwC =tx_power_dBm_real+ (10*log10(abs(h_imag_wCluster)^2));
% SignalRx_imagC = tx_power_dBm_real+(10*log10(abs(h_imag_Cluster)^2));
% disp('Received power ');
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster = ', num2str(SignalRx_C), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Clusterand 1 BIT Quantization = ', num2str(SignalRx_Cq), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster 2 BIT Quantization = ', num2str(SignalRx_Cqq), ' dBm']);
% 
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster = ', num2str(SignalRx_wC), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 1 BIT Quantization = ', num2str(SignalRx_wCq), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 2 BIT Quantization = ', num2str(SignalRx_wCqq), ' dBm']);
% 
% disp(['-> Tx-Rx Received Signal Strength with Cluster = ', num2str(SignalRx_imagC), ' dBm']);
% disp(['-> Tx-Rx Received Signal Strength without Cluster = ', num2str(SignalRx_imagwC), ' dBm']);
%%
% Pn = -100;
% SNR_C = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster)^2))-Pn;
% SNR_Cq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster_q)^2))-Pn;
% SNR_Cqq= tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster_qq)^2))-Pn;
% 
% SNR_wC = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster)^2))-Pn;
% SNR_wCq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster_q)^2))-Pn;
% SNR_wCqq =tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster_qq)^2))-Pn;
% 
% SNR_imagwC =tx_power_dBm_real+ (10*log10(abs(h_SISO_LOS_wp)^2))-Pn;
% SNR_imagC = tx_power_dBm_real+(10*log10(abs(h_SISO_wp)^2))-Pn;
% disp('Signal Noise Ratio with Pn = -100 dBm ');
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster = ', num2str(SNR_C), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Clusterand 1 BIT Quantization = ', num2str(SNR_Cq), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster 2 BIT Quantization = ', num2str(SNR_Cqq), ' dB']);
% 
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster = ', num2str(SNR_wC), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 1 BIT Quantization = ', num2str(SNR_wCq), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 2 BIT Quantization = ', num2str(SNR_wCqq), ' dB']);
% 
% disp(['-> Tx-Rx Received Signal Strength with Cluster = ', num2str(SNR_imagC), ' dB']);
% disp(['-> Tx-Rx Received Signal Strength without Cluster = ', num2str(SNR_imagwC), ' dB']);
% 
% R_imagwC = floor((mean(log2(1+SNR_imagwC))));
% R_imagC = floor((mean(log2(1+SNR_imagC))));
% R_C = floor((mean(log2(1+SNR_C))));
% R_Cq = floor((mean(log2(1+SNR_Cq))));
% R_Cqq = floor((mean(log2(1+SNR_Cqq))));
% R_wC = floor((mean(log2(1+SNR_wC))));
% R_wCq = floor((mean(log2(1+SNR_wCq))));
% R_wCqq = floor(mean(log2(1+SNR_wCqq)));
% 
% % R_imagwC = floor((mean(log2(1+(tx_power_dBm_real+ (10*log10(abs(h_SISO_LOS_wp)^2))-Pn)))));
% % R_imagC = floor((mean(log2(1+(tx_power_dBm_real+ (10*log10(abs(h_SISO_wp)^2))-Pn)))));
% % R_C = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(20*log10(abs(mean(transpose(g_wp)) *  mean(h_Cluster))^2))-Pn))))));
% % R_Cq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_q)) * mean(h_Cluster))^2))-Pn))))));
% % R_Cqq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_qq)) * mean(h_Cluster))^2))-Pn))))));
% % R_wC = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp)) * mean(h_wCluster))^2))-Pn))))));
% % R_wCq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_q)) * mean(h_wCluster))^2))-Pn))))));
% % R_wCqq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_qq)) * mean(h_wCluster))^2))-Pn))))));
% 
% disp('Ergodic Achievable rate');
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster = ', num2str(R_C), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Clusterand 1 BIT Quantization = ', num2str(R_Cq), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster 2 BIT Quantization = ', num2str(R_Cqq), ' bits/s/Hz']);
% 
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster = ', num2str(R_wC), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 1 BIT Quantization = ', num2str(R_wCq), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 2 BIT Quantization = ', num2str(R_wCqq), ' bits/s/Hz']);
% 
% disp(['-> Tx-Rx Received Signal Strength with Cluster = ', num2str(R_imagC), ' bits/s/Hz']);
% disp(['-> Tx-Rx Received Signal Strength without Cluster = ', num2str(R_imagwC), ' bits/s/Hz']);
% 
% %% 
% %creare una tabella in cui inserisco le 20 posizioni di test e mettiamo in
% %una colonna la banda, nella seconda l'angolo min, nella terza l'angolo
% %max, nella quarta il valore effettivo dell'angolo di ricezione. 
% varType = ["double","double","double","double"];
% varNames = ["Iteration Number", "Bit Error Rate", "Bit Error Rate 1 BIT", "Bit Error Rate 2 BIT"];
% T = table('Size',[20,4],'VariableTypes',varType,'VariableNames',varNames);
% T{:,1} = linspace(1,20,20)';
% T{:,2} = BitErrorRate_wprx'; T{:,3} = BitErrorRate_wprxq'; T{:,4} = BitErrorRate_wprxqq';
% T
% %% Integration of Tw Power in the model
% %Per calcolare la potenza in ricezione espressa in dBm conoscendo la potenza in trasmissione
% % espressa in dBm e la funzione di trasferimento del canale, è necessario considerare il guadagno
% % o l'attenuazione introdotti dal canale.
% % La potenza in ricezione può essere calcolata utilizzando la seguente formula:
% %P_rx(dBm) = P_tx(dBm) + G_channel(dB)
% %in which
% %P_rx(dBm) = received power in dBm
% %P_tx(dBm) = transmitted power in dBm
% %G_channel(dB) = gain or attenuation of the channel in dB
% %G_channel(dB) = 10log10(|H(f)|^2)
% %with |H(f)| transfer function of the channel at frequency f
% 
% %TOT_CHANNEL = fft(Tot_Channel_wp1); %Transfer function of channel
% Pw_dBm_Cluster = 10*log10(abs(Tot_Channel_Cluster).^2);
% Pw_dBm_Clusterq = 10*log10(abs(Tot_Channel_Clusterq).^2);
% Pw_dBm_Clusterqq = 10*log10(abs(Tot_Channel_Clusterqq).^2);
% Pw_dBm_wCluster = 10*log10(abs(Tot_Channel_wCluster).^2);
% Pw_dBm_wClusterq = 10*log10(abs(Tot_Channel_wClusterq).^2);
% Pw_dBm_wClusterqq = 10*log10(abs(Tot_Channel_wClusterqq).^2);
% Pw_dBm_imagCluster = 10*log10(abs(h_SISO_wp_imagCluster).^2);
% Pw_dBm_imagwCluster = 10*log10(abs(h_SISO_wp_imagwCluster).^2);
% 
% %Pw_dBm_H = 10*log10(abs(TOT_CHANNEL).^2); %Power associated to the channel (pag. 193 BOOK -> Teoria dei segnali)
% 
% Pw_dBm_rx_Cluster = tx_power_Corr_dBm + Pw_dBm_Cluster;
% Pw_dBm_rx_Clusterq = tx_power_Corr_dBm + Pw_dBm_Clusterq;
% Pw_dBm_rx_Clusterqq = tx_power_Corr_dBm + Pw_dBm_Clusterqq;
% Pw_dBm_rx_wCluster = tx_power_Corr_dBm + Pw_dBm_wCluster;
% Pw_dBm_rx_wClusterq = tx_power_Corr_dBm + Pw_dBm_wClusterq;
% Pw_dBm_rx_wClusterqq = tx_power_Corr_dBm + Pw_dBm_wClusterqq;
% Pw_dBm_rx_imagCluster = tx_power_Corr_dBm + Pw_dBm_imagCluster;
% Pw_dBm_rx_imagwCluster = tx_power_Corr_dBm + Pw_dBm_imagwCluster;
% 
% disp('Received power considering transmitted power');
% disp(['Cluster and continuous phase = ' , num2str(Pw_dBm_rx_Cluster),' dBm']);
% disp(['Cluster and 1 bit quantized phase = ' , num2str(Pw_dBm_rx_Clusterq),' dBm']);
% disp(['Cluster and 2 bit quantized phase = ' , num2str(Pw_dBm_rx_Clusterqq),' dBm']);
% disp(['Without cluster and continuous phase = ' , num2str(Pw_dBm_rx_wCluster),' dBm']);
% disp(['Without cluster and 1 bit quantized phase = ' , num2str(Pw_dBm_rx_wClusterq),' dBm']);
% disp(['Without cluster and 2 bit quantized phase = ' , num2str(Pw_dBm_rx_wClusterqq),' dBm']);
% disp(['Tx-Rx with cluster = ', num2str(Pw_dBm_rx_imagCluster), ' dBm']);
% disp(['Tx-Rx without cluster = ', num2str(Pw_dBm_rx_imagwCluster), ' dBm']);
% 
% %%
% function [figureh, axesh] = get_figure_axes (fontsize, equalflag)
% figureh = figure('Color', [1 1 1]);
% axesh = axes('Parent',figureh);
%     if equalflag
%         set(axesh, 'DataAspectRatio', [1 1 1], 'FontSize', fontsize, 'FontWeight', 'bold',...
%             'LineWidth', 2);
%     else
%         set(axesh, 'FontSize', 13, 'FontWeight', 'bold','LineWidth', 2);
%     end
% 
% end
% 
% 
% 
% %% Selection of corresponding S-parameters
% 
% 
% 
% %%
% 
% function MultipleDropdownMenus(min_f,max_f)
%     % Create the windows
%     fig = figure('Position', [0, 0, 600, 300], 'Name', 'Circuit parameters');
%     % Creare etichette per le caselle di testo
% 
%     % Define options 
%     uicontrol('Style', 'text', 'Position', [0, 250, 200, 25],'String','Frequency value [GHz] : ');
%     edit1 = uicontrol('Style', 'edit', 'Position', [170, 250, 50, 25]);
% 
%     options1 = {'L = 0.4 nH', 'L = 0.42 nH', 'L = 0.44 nH','L = 0.45 nH','L = 0.46 nH','L = 0.48 nH','L = 0.5 nH'};
%     options2 = {'R = 0.5 Ohm', 'R = 0.54 Ohm', 'R = 0.58 Ohm', 'R = 0.6 Ohm','R = 0.62 Ohm', 'R = 0.66 Ohm', 'R = 0.7 Ohm'};
%     options3 = {'C = 0.11 pF', 'C = 0.15 pF', 'C = 0.19 pF', 'C = 0.21 pF','C = 0.23 pF', 'C = 0.27 pF', 'C = 0.31 pF'};
% 
%     default_value_L = 'L = 0.45 nH';
%     default_value_R = 'R = 0.6 Ohm';
%     default_value_C = 'C = 0.21 pF';
% 
%     % Trovare l'indice del valore di default nell'elenco delle opzioni
%     default_indexL = find(strcmp(options1, default_value_L));
%     default_indexR = find(strcmp(options2, default_value_R));
%     default_indexC = find(strcmp(options3, default_value_C));
% 
%     uicontrol('Style', 'text', 'Position', [150, 215, 200, 25],'String','Modify one parameter per time','BackgroundColor','red');
% 
% 
%     uicontrol('Style', 'text', 'Position', [0, 175, 200, 25],'String','Inductance value [nH] : ');
%     dropdown1 = uicontrol('Style', 'popupmenu', ...
%                           'String', options1, ...
%                           'Position', [160, 150, 200, 50],'Value',default_indexL);
%                           %'Callback', @dropdown1Callback);
% 
%     uicontrol('Style', 'text', 'Position', [0, 135, 200, 25],'String','Resistance value [Ohm] : ');
%     dropdown2 = uicontrol('Style', 'popupmenu', ...
%                           'String', options2, ...
%                           'Position', [160, 110, 200, 50],'Value',default_indexR);
%                           %'Callback', @dropdown2Callback);
% 
%     uicontrol('Style', 'text', 'Position', [0, 95, 200, 25],'String','Capacitance value [pF] : ');                      
%     dropdown3 = uicontrol('Style', 'popupmenu', ...
%                           'String', options3, ...
%                           'Position', [160, 80, 200, 50],'Value',default_indexC);
%     %'Callback', @dropdown3Callback);
% 
%     % Creare il pulsante
%     button = uicontrol('Style', 'pushbutton', ...
%         'String', 'RUN', ...
%         'Position', [400, 150, 100, 50], ...
%         'Callback', @buttonCallback);
% 
%     % Variabili per memorizzare i valori selezionati
%     selectedValue1 = '';
%     selectedValue2 = '';
%     selectedValue3 = '';
% 
%     % Callback
%     function buttonCallback(~, ~)
%         value1 = str2double(get(edit1,'String'));%str2double(edit1.String);
% 
%         val1 = dropdown1.Value;
%         val2 = dropdown2.Value;
%         val3 = dropdown3.Value;
%         selectedValue1 = options1{val1};
%         selectedValue2 = options2{val2};
%         selectedValue3 = options3{val3};
% 
%         if value1 <  min_f|| value1 > max_f
%             errMess = matlab.lang.correction.AppendArgumentsCorrection('"frequency"');
%             error(errMess, 'Error. Frequency out of range.');
%         else
%             disp(['Work frequency : ', num2str(value1), ' GHz']);
%         end
% 
%         switch selectedValue1
%             case 'L = 0.4 nH'
%                 S_V_L = 0.4;
%             case 'L = 0.42 nH'
%                 S_V_L = 0.42;
%             case 'L = 0.44 nH'
%                 S_V_L = 0.44;
%             case 'L = 0.46 nH'
%                 S_V_L = 0.46;
%             case 'L = 0.48 nH'
%                 S_V_L = 0.46;
%             case 'L = 0.5 nH'
%                 S_V_L = 0.46;
%             otherwise
%                 S_V_L = default_value_L;
%         end
% 
%         switch selectedValue2
%             case 'R = 0.5 Ohm'
%                 S_V_R = 0.5;
%             case 'R = 0.54 Ohm'
%                 S_V_R = 0.54;
%             case 'R = 0.58 Ohm'
%                 S_V_R = 0.58;
%             case 'R = 0.62 Ohm'
%                 S_V_R = 0.62;
%             case 'R = 0.66 Ohm'
%                 S_V_R = 0.66;
%             case 'R = 0.7 Ohm'
%                 S_V_R = 0.7;
%             otherwise
%                 S_V_R = default_value_R;
%         end
% 
%         switch selectedValue3
%             case 'C = 0.11 pF'
%                 S_V_C = 0.11;
%             case 'C = 0.15 pF'
%                 S_V_C = 0.15;
%             case 'C = 0.19 pF'
%                 S_V_C = 0.19;
%             case 'C = 0.23 pF'
%                 S_V_C = 0.23;
%             case 'C = 0.27 pF'
%                 S_V_C = 0.27;
%             case 'C = 0.31 pF'
%                 S_V_C = 0.31;
%             otherwise
%                 S_V_C = default_value_C;
%         end
% 
%         % Visualizza il valore della variabile
% 
%         disp('Varactor diode circuit values : ')
%         disp(['                               -> Inductance value : ', num2str(S_V_L),' nH']);
%         disp(['                               -> Resistance value : ', num2str(S_V_R),' Ohm']);
%         disp(['                               -> Capacitance value: ', num2str(S_V_C),' pF']);
% 
%         assignin('base', 'Inductance',S_V_L);
%         assignin('base', 'Capacitance',S_V_C);
%         assignin('base', 'Resistance',S_V_R);
%         assignin('base', 'WorkFrequency',value1);
%     end
% end

    