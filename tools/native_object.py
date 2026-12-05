"""Assemble and read the release's relocatable 32-bit ELF objects."""
import struct
import llvmlite.binding as llvm


def assemble(source):
    llvm.initialize_all_targets();llvm.initialize_all_asmprinters();llvm.initialize_native_asmparser()
    escaped=''.join(f'\\{b:02X}' if b<32 or b>126 or b in (34,92) else chr(b) for b in source.encode('utf-8'))
    module=llvm.parse_assembly('target triple = "i686-pc-linux-gnu"\nmodule asm "'+escaped+'"')
    return llvm.Target.from_triple('i686-pc-linux-gnu').create_target_machine(reloc='static',opt=3).emit_object(module)


def object_data(obj):
    if obj[:7]!=b'\x7fELF\x01\x01\x01':raise ValueError('Expected a 32-bit little-endian ELF object.')
    header=struct.unpack_from('<HHIIIIIHHHHHH',obj,16)
    sections=[struct.unpack_from('<IIIIIIIIII',obj,header[5]+i*header[10]) for i in range(header[11])]
    def data(i):
        row=sections[i];return obj[row[4]:row[4]+row[5]]
    def string(buffer,offset):return buffer[offset:buffer.index(b'\0',offset)].decode('ascii')
    byname={string(data(header[12]),row[0]):i for i,row in enumerate(sections)}
    strings=data(sections[byname['.symtab']][6])
    indexed=[(string(strings,row[0]),row[1],row[5]) for row in struct.iter_unpack('<IIIBBH',data(byname['.symtab']))]
    code=data(byname['.text'])
    symbols={name:value for name,value,section in indexed if section==byname['.text'] and name}
    links=[]
    for offset,info in struct.iter_unpack('<II',data(byname['.rel.text']) if '.rel.text' in byname else b''):
        name,value,section=indexed[info>>8];kind=info&255
        if kind not in (1,2,4) or section not in (0,0xfff1,byname['.text']):raise ValueError('Unsupported relocation.')
        internal=section==byname['.text']
        imported=None if internal else ('address_'+str(value) if section==0xfff1 else name)
        links.append(dict(offset=offset,kind=kind,target=value if internal else 0,importName=imported,
                          addend=struct.unpack_from('<i',code,offset)[0]))
    return code,symbols,links
