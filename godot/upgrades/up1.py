import sys
p = sys.argv[1]
s = open(p).read()
R = [
 ("\tenv.fog_density = 0.006\n\twe.environment = env\n",
  "\tenv.fog_density = 0.006\n\tif preset >= 1:\n\t\tenv.glow_enabled = true\n\t\tenv.glow_intensity = 0.7\n\t\tenv.glow_bloom = 0.08\n\t\tenv.glow_hdr_threshold = 0.9\n\tenv.adjustment_enabled = true\n\tenv.adjustment_saturation = 1.15\n\tenv.adjustment_contrast = 1.07\n\twe.environment = env\n"),
 ("\tvar tf := 75.0\n\tif boost_t > 0.0:",
  "\tvar tf := 75.0 + clampf((speed - 24.0) * 0.22, 0.0, 8.0)\n\tif boost_t > 0.0:"),
]
for o, n in R:
    if n in s:
        print("already applied")
    else:
        assert s.count(o) == 1, o[:40]
        s = s.replace(o, n)
open(p, "w").write(s)
print("ok")
