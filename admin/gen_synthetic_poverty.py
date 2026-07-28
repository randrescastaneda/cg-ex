import numpy as np, pandas as pd, os
rng = np.random.default_rng(20260721)
N=12000; LINE=3.00; PPP=18.0; CPI={2018:86.38,2023:110.25}
OUT="/mnt/user-data/outputs"; os.makedirs(OUT,exist_ok=True)
SECTORS=["urban","rural_nonag","rural_ag"]; SHARE=[0.40,0.25,0.35]
MU18={"urban":1.89,"rural_nonag":1.54,"rural_ag":1.18}
SIG ={"urban":0.72,"rural_nonag":0.72,"rural_ag":0.70}
EDUC={"urban":10.0,"rural_nonag":7.0,"rural_ag":4.0}
GROW0={"urban":0.05,"rural_nonag":0.045,"rural_ag":0.04}   # modest real growth
DSIG=0.09                                                  # real top-heaviness -> Gini up
UP0={"urban":0.02,"rural_nonag":0.05,"rural_ag":0.30}      # 2023 artifact by sector
UPZ={"urban":0.0,"rural_nonag":0.0,"rural_ag":-0.10}       # poorer rural_ag get more

def wpov(x,w,l=LINE):
    m=np.isfinite(x)&(x>0); return np.sum(w[m]*(x[m]<l))/np.sum(w[m])
def wmean(x,w):
    m=np.isfinite(x)&(x>0); return np.sum(x[m]*w[m])/np.sum(w[m])
def wgini(x,w):
    m=np.isfinite(x)&(x>0); x=x[m];w=w[m];o=np.argsort(x);x=x[o];w=w[o]
    cw=np.cumsum(w);cw/=cw[-1];cxw=np.cumsum(x*w);cxw/=cxw[-1]
    return 1-np.sum((cxw[1:]+cxw[:-1])*(cw[1:]-cw[:-1]))
def wq(x,w,qs):
    m=np.isfinite(x)&(x>0);x=x[m];w=w[m];o=np.argsort(x);x=x[o];w=w[o]
    cw=(np.cumsum(w)-0.5*w)/np.sum(w);return np.interp(qs,cw,x)

def build(year):
    sec=rng.choice(SECTORS,size=N,p=SHARE); z=rng.normal(0,1,N)
    mu=np.array([MU18[s] for s in sec]); sg=np.array([SIG[s] for s in sec])
    if year==2023:
        mu=mu+np.array([GROW0[s] for s in sec]); sg=sg+DSIG
    comp=np.exp(mu+sg*z)
    if year==2023:
        up=np.clip(np.array([UP0[s] for s in sec])+np.array([UPZ[s] for s in sec])*z
                   +rng.normal(0,0.05,N),0,None); supp=comp*up
    else: supp=np.zeros(N)
    educ=np.clip(np.array([EDUC[s] for s in sec])+2.0*z+rng.normal(0,1.2,N)
                 +(0.5 if year==2023 else 0.0),0,18)
    hh=np.clip(np.round(4.2-0.5*z+rng.normal(0,1.1,N)),1,12).astype(int)
    dw=1.0/np.clip(0.45+0.10*z,0.25,0.75)
    reg=rng.choice(["N","S","E","W","C","K"] if year==2023 else
                   ["NOR","SOU","EAS","WES","CEN","CAP"],size=N)
    cpi=CPI[year]; fac=hh*30*(cpi/100.0)*PPP
    fs=np.clip(0.62-0.09*z+rng.normal(0,0.04,N),0.25,0.80)
    cn=comp*fac; food=cn*fs; nonfood=cn*(1-fs); supp_nom=supp*fac
    df=pd.DataFrame(dict(hhid=np.arange(1,N+1)+(0 if year==2018 else 100000),
        year=year, region=reg, sector=sec, educ_years=np.round(educ,1),
        hh_size=hh, hh_weight=np.round(dw*7.5,3),
        cons_food=np.round(food,1), cons_nonfood=np.round(nonfood,1), cpi=cpi))
    if year==2023: df["cons_supp"]=np.round(supp_nom,1)
    bad=rng.choice(N,size=22,replace=False)
    df.loc[bad[:8],"cons_food"]=np.nan
    df.loc[bad[8:14],["cons_food","cons_nonfood"]]=0.0
    df.loc[bad[14:20],"cons_nonfood"]=-df.loc[bad[14:20],"cons_nonfood"].abs()
    df["_comp"]=comp; df["_total"]=comp+supp
    return df

d18=build(2018); d23=build(2023)
def welf(df,cols):
    agg=df[cols].sum(axis=1,min_count=1)
    ok=df[cols].ge(0).all(axis=1)&df["cons_food"].gt(0)&df["cons_food"].notna()
    return (agg/df["hh_size"]/30/(df["cpi"]/100)/PPP).where(ok).values,(df["hh_weight"]*df["hh_size"]).values
common=["cons_food","cons_nonfood"]; tot=["cons_food","cons_nonfood","cons_supp"]
w18,pw18=welf(d18,common); wc,pw=welf(d23,common); wt,_=welf(d23,tot)

print("OVERALL 2018comp pov %.1f gini %.3f mean %.2f | 2023comp pov %.1f gini %.3f | 2023HEAD pov %.1f gini %.3f mean %.2f"%(
 wpov(w18,pw18)*100,wgini(w18,pw18),wmean(w18,pw18),wpov(wc,pw)*100,wgini(wc,pw),wpov(wt,pw)*100,wgini(wt,pw),wmean(wt,pw)))
print("mean growth head %.1f%%/yr comp %.1f%%/yr"%(((wmean(wt,pw)/wmean(w18,pw18))**0.2-1)*100,((wmean(wc,pw)/wmean(w18,pw18))**0.2-1)*100))
for s in SECTORS:
    a=d18['sector'].values==s; b=d23['sector'].values==s
    print("  %-11s 2018 %.1f  23comp %.1f  23HEAD %.1f  fall %.1f"%(s,wpov(w18[a],pw18[a])*100,wpov(wc[b],pw[b])*100,wpov(wt[b],pw[b])*100,wpov(w18[a],pw18[a])*100-wpov(wt[b],pw[b])*100))
qs=np.linspace(0.05,0.95,10)
print("GIC overall head:"," ".join("%3.0f"%g for g in (wq(wt,pw,qs)/wq(w18,pw18,qs)-1)*100))
ba=d23['sector'].values=='rural_ag'; aa=d18['sector'].values=='rural_ag'
print("GIC rural_ag head:"," ".join("%3.0f"%g for g in (wq(wt[ba],pw[ba],qs)/wq(w18[aa],pw18[aa],qs)-1)*100))
P0=wpov(w18,pw18)*100;P1=wpov(wt,pw)*100;Pg=wpov(w18*(wmean(wt,pw)/wmean(w18,pw18)),pw18)*100
print("Datt-Ravallion head: total %.1f growth %.1f redistribution %.1f"%(P1-P0,Pg-P0,P1-Pg))
print("rural_ag head growth %.1f%%/yr vs ag VA 1.0%%/yr"%(((wmean(wt[ba],pw[ba])/wmean(w18[aa],pw18[aa]))**0.2-1)*100))
def des(d,w):
    m=np.isfinite(w)&(w>0)
    return np.column_stack([np.ones(m.sum()),d['educ_years'].values[m],d['hh_size'].values[m],
        (d['sector'].values=='rural_nonag').astype(float)[m],(d['sector'].values=='rural_ag').astype(float)[m]]),m
X18,m18=des(d18,w18); beta,_,_,_=np.linalg.lstsq(X18,np.log(w18[m18]),rcond=None)
X23,m23=des(d23,wt); res=np.log(wt[m23])-X23@beta; res=res-res.mean(); s23=d23['sector'].values[m23]
print("resid (centered) "+" ".join("%s %+.3f"%(s,res[s23==s].mean()) for s in SECTORS))

for df,f in [(d18,"survey_2018"),(d23,"survey_2023")]:
    df.drop(columns=[c for c in df if c.startswith("_")]).to_stata(f"{OUT}/{f}.dta",write_index=False,version=118)
na18=wmean(w18,pw18)/0.55; years=list(range(2013,2024))
pd.DataFrame(dict(year=years,
    gdp_pc_real=[round(100*1.01**(y-2021),2) for y in years],
    hfce_pc_real=[round(100*1.015**(y-2021),2) for y in years],
    va_agriculture_real=[round(100*1.01**(y-2021),2) for y in years],
    va_nonag_real=[round(100*1.013**(y-2021),2) for y in years],
    hfce_pc_day=[round(na18*1.015**(y-2018),3) for y in years],
    cpi=[round(100*1.05**(y-2021),2) for y in years], ppp_2021=PPP,
    pop_index=[round(100*1.012**(y-2021),2) for y in years])).to_stata(f"{OUT}/macro_series.dta",write_index=False,version=118)
pd.DataFrame(dict(region_2018=["NOR","SOU","EAS","WES","CEN","CAP"],region_2023=["N","S","E","W","C","K"],
    region_name=["North","South","East","West","Central","Capital"])).to_stata(f"{OUT}/region_crosswalk.dta",write_index=False,version=118)
print("WROTE all files")
