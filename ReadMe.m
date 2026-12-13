# Structural Steel Optimization Sizing & Performance Explorer Toolbox
Addison Mooney  

---

## 1. Problem & Algorithmic Solution
Sizing wide-flange shapes under uniform distribution loads presents a fundamental optimization challenge in structural engineering. Precise calculation practices require testing values manually across dense section handbooks, which often results in over-engineered, heavy structural footprints. 

This toolbox addresses this challenge using an accessible, automated checking algorithm. The system loops through a properties table vector to evaluate three simultaneous AISC design limits:
-Bending Stress Capacity Threshold:** $M_u = \frac{w_u L^2}{8} \le \phi M_n = \frac{0.9 F_y Z_x}{12}$
-Shear Force Capacity Threshold:** $V_u = \frac{w_u L}{2} \le \phi V_n = 1.0 (0.6 F_y d t_w)$
-Deflection Sag Service Threshold:** $\Delta_{\text{actual}} = \frac{5 w_L L^4}{384 E I_x} \le \Delta_{\text{allowed}} = \frac{L \times 12}{360}$

A structural tracking parameter (Performance-to-Mass Efficiency Index) is implemented to find the best structural component.

---

## 2. Toolbox Dataset Metrics 
The toolbox features a MATLAB data file called `beam_dataset.mat` that loads directly into the workspace when initialized. 
-AISC_Manual_Label: Text array column identifying the wide-flange cross-section profiles.
-W: Member mass weight density variable ($lbs/ft$).
-d / tw: Material geometric depth and center web structural profile widths ($inches$).
-Ix: Area Moment of Inertia controlling mechanical deflection resistance ($in^4$).
-Zx: Plastic Section Modulus governing strength resistance properties ($in^3$).

Because this asset uses a file format, it completely eliminates data type parsing errors or user-end file conversions.

---

## 3. Visualization Interface 
The plotting engine outputs a custom graph mapping the design space boundaries. It charts member linear weight against peak capacity utilization ratios. 

Unsafe profiles that fail code parameters are marked as red data distributions, safe alternatives appear in green, and a distinct anchor star highlights the best choice. This plot visually demonstrates how changing engineering inputs shifts the balance between structural safety limits and material weight constraints.
