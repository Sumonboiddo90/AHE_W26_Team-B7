"""Build the polling-only system firmware without Vitis workspace services."""
import os,struct,subprocess,tempfile,sys,zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def check_hw(folder):
    target='accelerated' if accelerated else 'system'
    with zipfile.ZipFile(folder/(target+'.xsa')) as z:
        if z.testzip(): raise ValueError('XSA CRC failure')
        hw=ET.fromstring(z.read('processor.hwh'))
        marker=bytes.fromhex('aa995566')
        a=z.read((target+'.bit'))
        b=(folder/(target+'.bit')).read_bytes()
        if a[a.index(marker):]!=b[b.index(marker):]:raise ValueError('Configuration payload mismatch')
    ranges={n.get('INSTANCE'):(int(n.get('BASEVALUE'),0),int(n.get('HIGHVALUE'),0)) for n in hw.iter('MEMRANGE')}
    for k,v in dict(memI=(0,131071),memD=(0,131071),gpio=(0x40000000,0x4000ffff),timer=(0x41c00000,0x41c0ffff)).items():
        if ranges.get(k)!=v:raise ValueError(k)
    if accelerated and ranges.get('hwfft')!=(0x44a00000,0x44a0ffff):
        raise ValueError('hwfft address')
    cpu=next(n for n in hw.iter() if n.get('INSTANCE')=='mb' and n.get('MODTYPE')=='microblaze')
    params={n.get('NAME'):n.get('VALUE') for n in cpu.iter('PARAMETER')}
    for k in ['C_ENDIANNESS','C_USE_BARREL','C_USE_HW_MUL']:
        if params.get(k)!='1':raise ValueError(k)
    print('XSA CRC, configuration payload, CPU options and memory map verified')
def check_elf(path):
    b=path.read_bytes()
    if b[:6]!=b'\x7fELF\x01\x01' or struct.unpack_from('<HH',b,16)!=(2,189):raise ValueError('Expected little-endian MicroBlaze executable')
    entry,off=struct.unpack_from('<II',b,24)
    size,n=struct.unpack_from('<HH',b,42)
    loads=[]
    for i in range(n):
        kind,pos,va,pa,f,m,flags,align=struct.unpack_from('<8I',b,off+size*i)
        if kind!=1:continue
        if pa!=va or pos+f>len(b) or m<f or va+m>131072:raise ValueError('Invalid load segment')
        loads.append((va,va+m))
    if entry!=0 or not loads or min(loads)[0]!=0:raise ValueError('Missing reset vector')
    print(path.name,'entry 0, highest end (exclusive)',max(v for _,v in loads),'bytes')
accelerated='--accelerated' in sys.argv
if __name__=='__main__':
    folder=Path(sys.argv[1]).resolve()
    check_hw(folder)
    extra=['-DUSE_HLS','-Iscripts/polling'] if accelerated else []
    if '--verify' in sys.argv:
        for name in ['flight','measure']:check_elf(folder/(name+'.elf'))
        sys.exit()
    out=Path(tempfile.mkdtemp(prefix='b7mb_',dir=folder.parent))
    print('New firmware directory',out)
    cc=Path(os.environ.get('B7_MB','C:/AMDDesignTools/2025.2.1/gnu/microblaze/nt/bin/mb-gcc.exe'))
    env=dict(os.environ,PATH=str(cc.parent)+os.pathsep+os.environ['PATH'])
    for name,src in [('flight','sw/main.c'),('measure','bench/fft_benchmark.c')]:
        elf=out/(name+'.elf')
        subprocess.run([str(cc),*extra,'-mlittle-endian','-mxl-barrel-shift','-mno-xl-soft-mul','-O2','-Isw','-g','-Wall','-Wextra','-Werror','-nodefaultlibs',src,'sw/fft_software.c','-Wl,--defsym=_STACK_SIZE=0x4000,--defsym=_HEAP_SIZE=0x1000','-Wl,-u,sbrk','-lgloss','-Wl,--start-group','-lm','-lc','-lnosys','-lgloss','-lgcc','-Wl,--end-group','-Wl,-Map='+str(out/(name+'.map')),'-o',str(elf)],cwd=root,env=env,check=True)
        check_elf(elf)
