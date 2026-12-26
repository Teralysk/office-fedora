/* mfsensorgroup.dll minimale : Wine ne la fournit pas, PowerPoint l'appelle (chargement differe) a la lecture d'un media.
 * La surveillance de camera renvoyee est valide mais ne signale jamais rien. */
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <unknwn.h>
DEFINE_GUID(IID_monitor, 0xd0cef145,0xb3f4,0x4340,0xa2,0xe5,0x7a,0x50,0x80,0xca,0x05,0xcb);
DEFINE_GUID(IID_unk, 0,0,0,0xc0,0,0,0,0,0,0,0x46);
struct monitor; 
struct vtbl { HRESULT (WINAPI *qi)(struct monitor *, REFIID, void **); ULONG (WINAPI *addref)(struct monitor *); ULONG (WINAPI *release)(struct monitor *);
              HRESULT (WINAPI *start)(struct monitor *); HRESULT (WINAPI *stop)(struct monitor *); };
struct monitor { const struct vtbl *v; LONG ref; IUnknown *cb; };
static BOOL same(REFIID a, REFIID b) { const ULONG *x = (const ULONG *)a, *y = (const ULONG *)b; return x[0]==y[0] && x[1]==y[1] && x[2]==y[2] && x[3]==y[3]; }
static ULONG WINAPI m_addref(struct monitor *m) { return InterlockedIncrement(&m->ref); }
static HRESULT WINAPI m_qi(struct monitor *m, REFIID iid, void **out)
{
    if (!out) return E_POINTER;
    if (same(iid, &IID_unk) || same(iid, &IID_monitor)) { *out = m; m_addref(m); return S_OK; }
    *out = NULL; return E_NOINTERFACE;
}
static ULONG WINAPI m_release(struct monitor *m)
{
    ULONG r = InterlockedDecrement(&m->ref);
    if (!r) { if (m->cb) IUnknown_Release(m->cb); HeapFree(GetProcessHeap(), 0, m); }
    return r;
}
static HRESULT WINAPI m_ok(struct monitor *m) { return S_OK; }
static const struct vtbl vt = { m_qi, m_addref, m_release, m_ok, m_ok };
__declspec(dllexport) HRESULT WINAPI MFCreateSensorActivityMonitor(IUnknown *cb, void **out)
{
    struct monitor *m;
    if (!out) return E_POINTER;
    *out = NULL;
    if (!cb) return E_INVALIDARG;
    if (!(m = HeapAlloc(GetProcessHeap(), 0, sizeof(*m)))) return E_OUTOFMEMORY;
    m->v = &vt; m->ref = 1; m->cb = cb; IUnknown_AddRef(cb); *out = m;
    return S_OK;
}
BOOL WINAPI DllMain(HINSTANCE h, DWORD r, void *p) { return TRUE; }
