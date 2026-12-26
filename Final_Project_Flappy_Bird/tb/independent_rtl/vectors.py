import re,pathlib
s=re.sub('//.*','',pathlib.Path('vectors.h').read_text())
nums=lambda a:[int(i) for i in re.findall(r'-?\d+',a)]
peaks=nums(s.split('golden_peaks[] =')[1].split(';')[0])
x=nums(s.split('golden_samples[][1024] =')[1].split(';')[0])
assert len(peaks)==19 and len(x)==19*1024
pathlib.Path('words.hex').write_text(''.join(f'{b&65535:04x}{a&65535:04x}\n' for a,b in zip(x[::2],x[1::2])))
pathlib.Path('peaks.hex').write_text(''.join(f'{a:08x}\n' for a in peaks))
