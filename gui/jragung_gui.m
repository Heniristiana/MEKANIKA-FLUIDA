function fig = jragung_gui()
% JRAGUNG_GUI Antarmuka grafis simulasi mekanika fluida Bendungan Jragung.
%   Jalankan:  >> jragung_gui        (MATLAB R2018b atau lebih baru)
%   Memerlukan folder ../matlab (jragung_defaults, jragung_model, jragung_export).
%   Tombol "Ekspor + GNUplot" menulis ../data lalu memanggil ../gnuplot/plot_all.gp.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'..','matlab'));

p0  = jragung_defaults();
fig = uifigure('Name','Simulasi Bendungan Jragung - Mekanika Fluida', ...
               'Position',[80 60 1180 680]);
root = uigridlayout(fig,[1 2]);
root.ColumnWidth = {290,'1x'};

% ================= Panel kiri: input =================
left = uipanel(root,'Title','Parameter Masukan');
gl = uigridlayout(left,[14 2]);
gl.RowHeight = repmat({26},1,14);
gl.ColumnWidth = {'1x',90};

labels = {'Q puncak banjir [m3/s]','Waktu puncak tp [jam]', ...
          'Durasi simulasi [jam]','Kedalaman MAN h_nwl [m]', ...
          'Lebar pelimpah L [m]','Koef. debit C [m^0.5/s]', ...
          'Tampungan MAN [juta m3]','Eksponen tampungan m', ...
          'Tinggi bendungan [m]','k tubuh bendungan [m/s]', ...
          'Tinggi jatuh P [m]','Panjang puncak [m]'};
vals = [p0.Q_peak, p0.t_peak, p0.T_sim, p0.h_nwl, p0.L_spill, ...
        p0.C_spill, p0.S_nwl/1e6, p0.m_S, p0.H_dam, p0.k_core, ...
        p0.P_spill, p0.L_dam];
ed = gobjects(1,numel(vals));
for i = 1:numel(vals)
    uilabel(gl,'Text',labels{i});
    ed(i) = uieditfield(gl,'numeric','Value',vals(i));
end
btnRun = uibutton(gl,'Text','Jalankan Simulasi','FontWeight','bold', ...
                  'ButtonPushedFcn',@(~,~) runSim());
btnRun.Layout.Column = [1 2];
btnGp = uibutton(gl,'Text','Ekspor + GNUplot', ...
                 'ButtonPushedFcn',@(~,~) runGnuplot());
btnGp.Layout.Column = [1 2];

% ================= Panel kanan: hasil =================
right = uigridlayout(root,[2 1]);
right.RowHeight = {'1x',150};
tabs = uitabgroup(right);

t1 = uitab(tabs,'Title','Penelusuran Banjir');  ax1 = uiaxes(t1,'Position',[10 10 800 420]);
t2 = uitab(tabs,'Title','Kurva Pelimpah');      ax2 = uiaxes(t2,'Position',[10 10 800 420]);
t3 = uitab(tabs,'Title','Rembesan');            ax3 = uiaxes(t3,'Position',[10 10 800 420]);
t4 = uitab(tabs,'Title','Hidrostatik');         ax4 = uiaxes(t4,'Position',[10 10 800 420]);
t5 = uitab(tabs,'Title','Loncatan Hidrolik');   ax5 = uiaxes(t5,'Position',[10 10 800 420]);

tbl = uitable(right,'ColumnName',{'Besaran','Nilai','Satuan'}, ...
              'ColumnWidth',{300,120,100});

runSim();

% ----------------------------------------------------------
    function p = readParams()
        p = jragung_defaults();
        p.Q_peak = ed(1).Value;  p.t_peak = ed(2).Value;
        p.T_sim  = ed(3).Value;  p.h_nwl  = ed(4).Value;
        p.h0     = p.h_nwl;
        p.L_spill = ed(5).Value; p.C_spill = ed(6).Value;
        p.S_nwl  = ed(7).Value*1e6; p.m_S = ed(8).Value;
        p.H_dam  = ed(9).Value;  p.k_core = ed(10).Value;
        p.P_spill = ed(11).Value; p.L_dam = ed(12).Value;
    end

    function runSim()
        p = readParams();
        r = jragung_model(p);

        cla(ax1); yyaxis(ax1,'left');
        plot(ax1,r.t_h,r.I,'b-',r.t_h,r.O,'r--','LineWidth',1.5);
        ylabel(ax1,'Debit [m^3/s]');
        yyaxis(ax1,'right');
        plot(ax1,r.t_h,r.h,'k-','LineWidth',1.2); hold(ax1,'on');
        yline(ax1,p.H_dam,'k:','Puncak bendungan');
        hold(ax1,'off'); ylabel(ax1,'Kedalaman air h [m]');
        xlabel(ax1,'t [jam]'); grid(ax1,'on');
        legend(ax1,{'Masuk','Keluar','Kedalaman'},'Location','east');
        title(ax1,'Penelusuran banjir waduk (level-pool, RK4)');

        cla(ax2);
        plot(ax2,r.rating(:,1),r.rating(:,2),'b-','LineWidth',1.5);
        xlabel(ax2,'H di atas mercu [m]'); ylabel(ax2,'Q [m^3/s]');
        grid(ax2,'on'); title(ax2,'Kurva debit pelimpah Q = C L H^{3/2}');

        cla(ax3);
        plot(ax3,r.phreatic(:,1),r.phreatic(:,2),'b-','LineWidth',1.5);
        xlabel(ax3,'x dari muka air hulu [m]'); ylabel(ax3,'y [m]');
        grid(ax3,'on'); title(ax3,'Garis freatik (Dupuit)');

        cla(ax4);
        plot(ax4,r.hydro(:,1),r.hydro(:,2)/1000,'m-','LineWidth',1.5);
        xlabel(ax4,'h [m]'); ylabel(ax4,'F [MN/m]'); grid(ax4,'on');
        title(ax4,'Gaya hidrostatik pada muka hulu');

        cla(ax5); yyaxis(ax5,'left');
        plot(ax5,r.jump_sweep(:,1),r.jump_sweep(:,4),'b-','LineWidth',1.5);
        ylabel(ax5,'Fr_1'); yyaxis(ax5,'right');
        plot(ax5,r.jump_sweep(:,1),r.jump_sweep(:,6),'r--','LineWidth',1.5);
        ylabel(ax5,'L_j [m]'); xlabel(ax5,'Q [m^3/s]'); grid(ax5,'on');
        title(ax5,'Loncatan hidrolik di kolam olak');

        if r.overtop, st = 'OVERTOPPING'; else, st = 'Aman'; end
        j = r.jump_peak;
        tbl.Data = {
            'Debit masuk puncak',       r.Ip,             'm3/s';
            'Debit keluar puncak',      r.Op,             'm3/s';
            'Reduksi puncak',           r.attn_pct,       '%';
            'Waktu tunda puncak',       r.lag_h,          'jam';
            'H maksimum di atas mercu', r.Hmax,           'm';
            'Jagaan tersisa',           r.freeboard,      'm';
            'Status',                   st,               '-';
            'Rembesan pada MAN',        r.Q_seep_nwl_Ls,  'L/s';
            'Froude di kaki pelimpah',  j(4),             '-';
            'Panjang loncatan',         j(6),             'm'};
    end

    function runGnuplot()
        p = readParams();
        jragung_export(p, fullfile(here,'..','data'), [500 1000 2000 3500]);
        cmd = sprintf('cd "%s" && gnuplot plot_all.gp', fullfile(here,'..','gnuplot'));
        [st,msg] = system(cmd);
        if st == 0
            uialert(fig,'Grafik PDF tersimpan di folder figures/.','GNUplot','Icon','success');
        else
            uialert(fig,['GNUplot gagal: ' msg],'GNUplot','Icon','error');
        end
    end
end
