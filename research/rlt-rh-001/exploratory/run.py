import resource,subprocess,sys,time
t=time.time(); p=subprocess.run(sys.argv[2:],stdout=open(sys.argv[1]+'.out','wb'),stderr=open(sys.argv[1]+'.err','wb'))
r=resource.getrusage(resource.RUSAGE_CHILDREN); print('exit',p.returncode,'wall_s',round(time.time()-t,1),'max_rss_MiB',r.ru_maxrss//1024)
